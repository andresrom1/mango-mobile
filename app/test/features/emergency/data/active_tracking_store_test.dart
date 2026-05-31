import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/emergency/data/active_tracking_store.dart';
import 'package:mango_mobile/features/emergency/domain/emergency_tracking.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final tracking = EmergencyTracking(
    token: 'abc123',
    trackingUrl: 'https://mango.broker/track/abc123',
    updateSecret: 'secreto',
    expiresAt: DateTime.parse('2026-05-31T18:00:00-03:00'),
  );

  late ActiveTrackingStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = ActiveTrackingStore(email: 'a@b.com');
  });

  test('sin tracking previo devuelve null', () async {
    expect(await store.read(), isNull);
  });

  test('round-trip preserva el tracking si no venció', () async {
    await store.write(tracking);
    final loaded = await store.read(now: DateTime.parse('2026-05-31T17:00:00-03:00'));
    expect(loaded, isNotNull);
    expect(loaded!.token, 'abc123');
    expect(loaded.updateSecret, 'secreto');
  });

  test('si venció, borra y devuelve null', () async {
    await store.write(tracking);
    final loaded = await store.read(now: DateTime.parse('2026-05-31T18:30:00-03:00'));
    expect(loaded, isNull);
    // Y quedó limpio para la próxima lectura.
    expect(await store.read(now: DateTime.parse('2026-05-31T17:00:00-03:00')), isNull);
  });

  test('clear borra el tracking', () async {
    await store.write(tracking);
    await store.clear();
    expect(await store.read(now: DateTime.parse('2026-05-31T17:00:00-03:00')), isNull);
  });

  test('scope por email: no filtra entre cuentas', () async {
    await store.write(tracking);
    final other = ActiveTrackingStore(email: 'otro@b.com');
    expect(await other.read(now: DateTime.parse('2026-05-31T17:00:00-03:00')), isNull);
  });

  test('email vacío es no-op', () async {
    final empty = ActiveTrackingStore(email: '');
    await empty.write(tracking);
    expect(await empty.read(), isNull);
  });
}
