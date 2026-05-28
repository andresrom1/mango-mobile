import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../domain/auth_exception.dart';

part 'auth_service.g.dart';

/// Web OAuth client ID (client_type: 3 en google-services.json).
/// Necesario en Android para que `googleAuth.idToken` venga firmado y Firebase
/// lo acepte. Sin esto, `GoogleSignIn().signIn()` puede devolver null tras
/// elegir cuenta, sin lanzar excepción.
const String _googleServerClientId =
    '760682999407-39b010i88bih0rog15argrsv3j49nfer.apps.googleusercontent.com';

/// Capa de identidad: maneja el login OAuth con Firebase (Google + Apple) y
/// expone el Firebase ID Token que el backend intercambia por un Sanctum token.
///
/// Los datos del usuario (nombre/email/foto) viajan en los claims del ID Token;
/// para Apple los capturamos en el primer login y los persistimos en el user de
/// Firebase (`updateDisplayName`) para que aparezcan en tokens posteriores.
class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  static const String _appleRelaySuffix = '@privaterelay.appleid.com';

  User? get currentUser => _auth.currentUser;

  /// Login con Google. Devuelve un Firebase ID Token fresco.
  Future<String> signInWithGoogle() async {
    debugPrint('[AuthService] signInWithGoogle: start');
    final googleSignIn = GoogleSignIn(serverClientId: _googleServerClientId);
    final GoogleSignInAccount? googleUser;
    try {
      googleUser = await googleSignIn.signIn();
    } catch (e, st) {
      debugPrint('[AuthService] signInWithGoogle: signIn() THREW: $e');
      debugPrint('$st');
      rethrow;
    }
    debugPrint(
        '[AuthService] signInWithGoogle: signIn() returned ${googleUser == null ? "null" : googleUser.email}');
    if (googleUser == null) {
      throw const AuthException(AuthErrorKind.cancelled);
    }

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    debugPrint(
        '[AuthService] signInWithGoogle: idToken=${googleAuth.idToken == null ? "NULL" : "len=${googleAuth.idToken!.length}"} accessToken=${googleAuth.accessToken == null ? "NULL" : "present"}');
    final OAuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    await _signIn(credential);
    debugPrint('[AuthService] signInWithGoogle: Firebase signIn OK, requesting fresh idToken');
    return _freshIdToken();
  }

  /// Login con Apple. Captura nombre/email en el primer login. Rechaza el email
  /// de relay ("Ocultar mi correo"): necesitamos el correo real para identificar
  /// al tomador.
  Future<String> signInWithApple() async {
    final String rawNonce = _generateNonce();
    final String hashedNonce = _sha256(rawNonce);

    final AuthorizationCredentialAppleID appleCredential;
    try {
      appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw const AuthException(AuthErrorKind.cancelled);
      }
      throw const AuthException(AuthErrorKind.unknown);
    }

    final OAuthCredential credential = OAuthProvider('apple.com').credential(
      idToken: appleCredential.identityToken,
      rawNonce: rawNonce,
    );

    final UserCredential userCredential = await _signIn(credential);
    final User? user = userCredential.user;

    // Primer login: Apple entrega nombre. Lo persistimos en el user de Firebase.
    final String? fullName = _composeName(
      appleCredential.givenName,
      appleCredential.familyName,
    );
    if (user != null && fullName != null && (user.displayName?.isEmpty ?? true)) {
      await user.updateDisplayName(fullName);
      await user.reload();
    }

    // "Ocultar mi correo" → email de relay. No sirve para identificar al tomador.
    final String? email = _auth.currentUser?.email;
    if (email != null && email.toLowerCase().endsWith(_appleRelaySuffix)) {
      await signOut();
      throw const AuthException(AuthErrorKind.appleRelayEmail);
    }

    return _freshIdToken();
  }

  /// ID Token fresco (fuerza refresh tras updates de perfil).
  Future<String> getFreshIdToken() => _freshIdToken();

  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }

  Future<UserCredential> _signIn(OAuthCredential credential) async {
    try {
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e, st) {
      debugPrint('[AuthService] _signIn: FirebaseAuthException code=${e.code} message=${e.message}');
      debugPrint('$st');
      throw const AuthException(AuthErrorKind.unknown);
    }
  }

  Future<String> _freshIdToken() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const AuthException(AuthErrorKind.unknown);
    }
    final String? token = await user.getIdToken(true);
    if (token == null) {
      throw const AuthException(AuthErrorKind.unknown);
    }
    return token;
  }

  String? _composeName(String? given, String? family) {
    final parts = [given, family].where((p) => p != null && p.isNotEmpty);
    if (parts.isEmpty) return null;
    return parts.join(' ');
  }

  String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String _sha256(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }
}

@Riverpod(keepAlive: true)
AuthService authService(Ref ref) => AuthService(FirebaseAuth.instance);
