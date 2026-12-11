import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mango_mobile/features/home/application/policy_document_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('muestra avisos solo para la sesión activa', () async {
    const key = 'policy_documents.active_audience';
    SharedPreferences.setMockInitialValues({key: 'sesion-activa'});
    final notifier = _RecordingNotifier();

    Future<bool> receive(String? audience) => processPolicyDocumentData({
      'type': 'policy_document',
      'audience': ?audience,
    }, notifier: notifier);

    expect(await receive('sesion-anterior'), isFalse);
    expect(await receive(null), isFalse);
    expect(await receive('sesion-activa'), isTrue);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
    expect(await receive('sesion-activa'), isFalse);
    expect(notifier.shown, 1);
  });
}

class _RecordingNotifier extends PolicyDocLocalNotifier {
  _RecordingNotifier() : super(FlutterLocalNotificationsPlugin());

  int shown = 0;

  @override
  Future<void> show() async {
    shown++;
  }
}
