import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// PLACEHOLDER — sobrescribir corriendo:
///
///     dart pub global activate flutterfire_cli
///     flutterfire configure
///
/// desde `app/`. Mientras este archivo sea el placeholder, `Firebase.initializeApp`
/// va a fallar (a propósito) y se atrapa en `main.dart` para que la app igual
/// arranque y muestre el login (cualquier intento real de OAuth fallará claro).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnimplementedError(
      'firebase_options.dart no está generado. Corré `flutterfire configure` en app/.',
    );
  }
}
