import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_token_store.g.dart';

/// Guarda el Sanctum token en almacenamiento seguro (Keychain/Keystore).
/// Es una credencial: NO va en SharedPreferences (spec v2 §Ciclo de vida).
///
/// Además cachea un snapshot liviano de la sesión (nombre/email/avatar + estado
/// de vinculación) para restaurar la UI en frío sin depender de la red.
class SecureTokenStore {
  SecureTokenStore(this._storage);

  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'mango_sanctum_token';
  static const String _snapshotKey = 'mango_session_snapshot';

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> writeToken(String token) => _storage.write(key: _tokenKey, value: token);

  Future<Map<String, dynamic>?> readSnapshot() async {
    final raw = await _storage.read(key: _snapshotKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> writeSnapshot(Map<String, dynamic> snapshot) {
    return _storage.write(key: _snapshotKey, value: jsonEncode(snapshot));
  }

  /// Borra token + snapshot (logout / sesión inválida).
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _snapshotKey);
  }
}

@Riverpod(keepAlive: true)
SecureTokenStore secureTokenStore(Ref ref) {
  return SecureTokenStore(
    const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ),
  );
}
