import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/weather/data/acp_history_store.dart';
import 'package:mango_mobile/features/weather/domain/acp_payload.dart';
import 'package:shared_preferences/shared_preferences.dart';

AcpPayload _aviso(String id, {AcpSeverity severity = AcpSeverity.severe}) =>
    AcpPayload(
      id: id,
      msgType: AcpMsgType.alert,
      event: 'TORMENTAS FUERTES',
      severity: severity,
      expiresAt: DateTime(2026, 1, 1, 18),
      areaDesc: 'CÓRDOBA: PUNILLA',
      polygon: const [
        [-31.40, -64.52],
        [-31.40, -64.47],
        [-31.44, -64.47],
      ],
      instruction: 'Movete a cubierto.',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('add persiste el aviso y all() lo devuelve', () async {
    final store = await AcpHistoryStore.open();
    await store.add(_aviso('urn:1'), firedAt: DateTime(2026, 1, 1, 12));

    final entries = store.all();
    expect(entries, hasLength(1));
    expect(entries.first.acp.id, 'urn:1');
    expect(entries.first.firedAt, DateTime(2026, 1, 1, 12));
    expect(entries.first.acp.polygon, hasLength(3));
  });

  test('los avisos quedan ordenados del más nuevo al más viejo', () async {
    final store = await AcpHistoryStore.open();
    await store.add(_aviso('urn:1'));
    await store.add(_aviso('urn:2'));

    final ids = store.all().map((e) => e.acp.id).toList();
    expect(ids, ['urn:2', 'urn:1']);
  });

  test('reagregar el mismo id lo reemplaza (Update), sin duplicar', () async {
    final store = await AcpHistoryStore.open();
    await store.add(_aviso('urn:1', severity: AcpSeverity.severe));
    await store.add(_aviso('urn:1', severity: AcpSeverity.extreme));

    final entries = store.all();
    expect(entries, hasLength(1));
    expect(entries.first.acp.severity, AcpSeverity.extreme);
  });

  test('recorta el historial a 50 entradas', () async {
    final store = await AcpHistoryStore.open();
    for (var i = 0; i < 55; i++) {
      await store.add(_aviso('urn:$i'));
    }
    expect(store.all(), hasLength(50));
  });

  test('toJson/fromJson hacen round-trip del payload', () {
    final original = _aviso('urn:rt', severity: AcpSeverity.extreme);
    final clone = AcpPayload.fromJson(original.toJson());

    expect(clone.id, original.id);
    expect(clone.severity, AcpSeverity.extreme);
    expect(clone.msgType, AcpMsgType.alert);
    expect(clone.expiresAt, original.expiresAt);
    expect(clone.areaDesc, original.areaDesc);
    expect(clone.instruction, original.instruction);
    expect(clone.polygon, original.polygon);
  });
}
