import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/weather/application/acp_message_processor.dart';
import 'package:mango_mobile/features/weather/data/acp_dedup_store.dart';
import 'package:mango_mobile/features/weather/data/acp_history_store.dart';
import 'package:mango_mobile/features/weather/data/weather_prefs_store.dart';
import 'package:mango_mobile/features/weather/domain/acp_payload.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime.parse('2026-05-29T15:00:00-03:00');

  // Polígono de Carlos Paz (de smn:test-push). Dentro: (-31.42, -64.495).
  Map<String, dynamic> data({
    String severity = 'Severe',
    String expires = '2026-05-29T16:07:00-03:00',
    String id = 'urn:oid:a',
  }) =>
      {
        'type': 'acp',
        'id': id,
        'msg_type': 'Alert',
        'event': 'TORMENTAS',
        'severity': severity,
        'expires_at': expires,
        'area_desc': 'CARLOS PAZ',
        'polygon':
            '[[-31.40,-64.52],[-31.40,-64.47],[-31.44,-64.47],[-31.44,-64.52],[-31.40,-64.52]]',
        'instruction': 'Cuidado.',
      };

  late AcpDedupStore dedup;
  late WeatherPrefsStore prefs;
  late AcpHistoryStore history;
  late List<AcpPayload> shown;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dedup = await AcpDedupStore.open();
    prefs = await WeatherPrefsStore.open();
    history = await AcpHistoryStore.open();
    shown = [];
  });

  AcpMessageProcessor build({
    DeviceLocation? location = (lat: -31.42, lon: -64.495),
  }) =>
      AcpMessageProcessor(
        dedup: dedup,
        prefs: prefs,
        getLocation: () async => location,
        showNotification: (acp) async => shown.add(acp),
        history: history,
      );

  test('device dentro del polígono → notifica y marca dedup', () async {
    final result = await build().process(data(), now: now);

    expect(result, AcpResult.notified);
    expect(shown, hasLength(1));
    expect(dedup.hasSeen('urn:oid:a', now: now), isTrue);
  });

  test('al notificar, guarda el aviso en el historial', () async {
    await build().process(data(), now: now);

    final entries = history.all();
    expect(entries, hasLength(1));
    expect(entries.first.acp.id, 'urn:oid:a');
  });

  test('device fuera del polígono → NO guarda en el historial', () async {
    await build(location: (lat: -32.41, lon: -63.23)).process(data(), now: now);
    expect(history.all(), isEmpty);
  });

  test('payload malformado → malformed, no notifica', () async {
    final bad = data()..remove('id');
    final result = await build().process(bad, now: now);

    expect(result, AcpResult.malformed);
    expect(shown, isEmpty);
  });

  test('aviso vencido → expired', () async {
    final result = await build().process(
      data(expires: '2026-05-29T14:00:00-03:00'),
      now: now,
    );
    expect(result, AcpResult.expired);
    expect(shown, isEmpty);
  });

  test('severidad apagada (Minor por default) → severityOff', () async {
    final result = await build().process(data(severity: 'Minor'), now: now);
    expect(result, AcpResult.severityOff);
    expect(shown, isEmpty);
  });

  test('mismo aviso dos veces → segunda vez duplicate', () async {
    final p = build();
    await p.process(data(), now: now);
    final second = await p.process(data(), now: now);

    expect(second, AcpResult.duplicate);
    expect(shown, hasLength(1));
  });

  test('sin ubicación → noLocation y NO marca dedup (permite reintento)',
      () async {
    final result = await build(location: null).process(data(), now: now);

    expect(result, AcpResult.noLocation);
    expect(shown, isEmpty);
    expect(dedup.hasSeen('urn:oid:a', now: now), isFalse);
  });

  test('device fuera del polígono → outside y NO marca dedup', () async {
    // Villa María, lejos de Carlos Paz.
    final result = await build(location: (lat: -32.41, lon: -63.23))
        .process(data(), now: now);

    expect(result, AcpResult.outside);
    expect(shown, isEmpty);
    expect(dedup.hasSeen('urn:oid:a', now: now), isFalse);
  });

  test('reintento tras noLocation: si después hay GPS, notifica', () async {
    await build(location: null).process(data(), now: now);
    final retry = await build().process(data(), now: now);

    expect(retry, AcpResult.notified);
    expect(shown, hasLength(1));
  });
}
