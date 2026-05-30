import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/claim/data/claim_lock_store.dart';
import 'package:mango_mobile/features/claim/domain/claim_report.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ClaimLockStore store;
  final notifiedAt = DateTime.parse('2026-05-30T18:00:00-03:00');
  final report = ClaimReport(
    pasName: 'Andrés Romero',
    pasPhone: '+5491100000000',
    notifiedAt: notifiedAt,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = ClaimLockStore(email: 'a@b.com');
  });

  test('sin lock previo devuelve null', () async {
    expect(await store.read(), isNull);
  });

  test('round-trip preserva nombre, teléfono y notifiedAt', () async {
    await store.write(report);
    final loaded = await store.read(now: notifiedAt);
    expect(loaded, isNotNull);
    expect(loaded!.pasName, 'Andrés Romero');
    expect(loaded.pasPhone, '+5491100000000');
    expect(loaded.notifiedAt, notifiedAt);
  });

  test('a las 47:59hs sigue vigente', () async {
    await store.write(report);
    final almost48 = notifiedAt.add(const Duration(hours: 47, minutes: 59));
    expect(await store.read(now: almost48), isNotNull);
  });

  test('a las 48hs exactas expira y se borra', () async {
    await store.write(report);
    final exact48 = notifiedAt.add(const Duration(hours: 48));
    expect(await store.read(now: exact48), isNull);
    // Y la próxima lectura sigue siendo null (se removió de SharedPreferences).
    expect(await store.read(now: notifiedAt), isNull);
  });

  test('scope por email: otro email no lee el lock ajeno', () async {
    await store.write(report);
    final otro = ClaimLockStore(email: 'otra@b.com');
    expect(await otro.read(now: notifiedAt), isNull);
  });

  test('clear borra el lock', () async {
    await store.write(report);
    await store.clear();
    expect(await store.read(now: notifiedAt), isNull);
  });

  test('email vacío es no-op (no rompe, no persiste)', () async {
    final anon = ClaimLockStore(email: '');
    await anon.write(report);
    expect(await anon.read(), isNull);
  });
}
