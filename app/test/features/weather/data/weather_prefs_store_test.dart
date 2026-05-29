import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/weather/data/weather_prefs_store.dart';
import 'package:mango_mobile/features/weather/domain/acp_payload.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late WeatherPrefsStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await WeatherPrefsStore.open();
  });

  test('default: Severe y Extreme prendidos, Minor y Moderate apagados', () {
    expect(store.isEnabled(AcpSeverity.minor), isFalse);
    expect(store.isEnabled(AcpSeverity.moderate), isFalse);
    expect(store.isEnabled(AcpSeverity.severe), isTrue);
    expect(store.isEnabled(AcpSeverity.extreme), isTrue);
  });

  test('setEnabled persiste el cambio', () async {
    await store.setEnabled(AcpSeverity.moderate, true);
    await store.setEnabled(AcpSeverity.severe, false);

    expect(store.isEnabled(AcpSeverity.moderate), isTrue);
    expect(store.isEnabled(AcpSeverity.severe), isFalse);
  });

  test('all() devuelve las 4 severidades', () {
    final map = store.all();
    expect(map.keys, containsAll(AcpSeverity.values));
    expect(map[AcpSeverity.extreme], isTrue);
    expect(map[AcpSeverity.minor], isFalse);
  });

  test('persiste entre instancias', () async {
    await store.setEnabled(AcpSeverity.minor, true);

    final store2 = await WeatherPrefsStore.open();
    expect(store2.isEnabled(AcpSeverity.minor), isTrue);
  });
}
