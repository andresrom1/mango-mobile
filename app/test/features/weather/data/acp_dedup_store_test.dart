import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/weather/data/acp_dedup_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AcpDedupStore store;
  final now = DateTime.parse('2026-05-29T15:00:00-03:00');
  final future = DateTime.parse('2026-05-29T16:00:00-03:00');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await AcpDedupStore.open();
  });

  test('un id no marcado todavía no fue visto', () {
    expect(store.hasSeen('urn:oid:a', now: now), isFalse);
  });

  test('después de markSeen el id figura como visto', () {
    store.markSeen('urn:oid:a', future, now: now);
    expect(store.hasSeen('urn:oid:a', now: now), isTrue);
  });

  test('ids distintos no colisionan', () {
    store.markSeen('urn:oid:a', future, now: now);
    expect(store.hasSeen('urn:oid:b', now: now), isFalse);
  });

  test('un id cuyo TTL venció se poda y deja de figurar como visto', () {
    store.markSeen('urn:oid:a', future, now: now);

    // "Ahora" avanza más allá del expires del aviso → se poda.
    final later = DateTime.parse('2026-05-29T17:00:00-03:00');
    expect(store.hasSeen('urn:oid:a', now: later), isFalse);
  });

  test('persiste entre instancias (mismo backend SharedPreferences)', () async {
    store.markSeen('urn:oid:a', future, now: now);

    final store2 = await AcpDedupStore.open();
    expect(store2.hasSeen('urn:oid:a', now: now), isTrue);
  });
}
