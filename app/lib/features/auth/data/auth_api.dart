import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/dio_client.dart';
import '../domain/auth_exception.dart';
import '../domain/auth_user.dart';

part 'auth_api.g.dart';

/// Llamadas al backend mobile para autenticación. Mapea respuestas a modelos
/// del dominio y errores HTTP a [AuthException] en voz de marca.
class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  /// Intercambia el Firebase ID Token por un Sanctum token.
  Future<SessionResult> session(String firebaseToken) async {
    try {
      debugPrint('[AuthApi] POST /auth/session');
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/session',
        data: {'firebase_token': firebaseToken},
      );
      debugPrint('[AuthApi] /auth/session status=${res.statusCode}');

      try {
        return SessionResult.fromJson(res.data!);
      } catch (e, st) {
        debugPrint('[AuthApi] /auth/session parse error: $e');
        debugPrint('[AuthApi] /auth/session response data was: ${res.data}');
        debugPrint('$st');
        rethrow;
      }
    } on DioException catch (e) {
      debugPrint('[AuthApi] /auth/session DioException type=${e.type}');
      debugPrint('[AuthApi] /auth/session status=${e.response?.statusCode}');
      debugPrint('[AuthApi] /auth/session response data=${e.response?.data}');
      throw _mapError(e);
    }
  }

  /// Cierra la sesión del dispositivo en el backend.
  Future<void> logout() async {
    try {
      await _dio.post<void>('/auth/logout');
    } on DioException {
      // El logout local procede igual aunque el backend no responda.
    }
  }

  /// Borra la cuenta en el backend, con todo lo que cuelga de ella.
  ///
  /// A diferencia de [logout], acá el error SÍ se propaga: si el backend no
  /// confirmó la baja, no podemos limpiar el dispositivo y decirle al usuario
  /// que su cuenta ya no existe.
  Future<void> deleteAccount() async {
    try {
      debugPrint('[AuthApi] DELETE /auth/account');
      await _dio.delete<void>('/auth/account');
    } on DioException catch (e) {
      // Sin esto, un backend viejo (404 porque la ruta todavía no está
      // desplegada) se ve igual que un 500: "Algo salió mal" y a adivinar.
      debugPrint('[AuthApi] /auth/account type=${e.type}');
      debugPrint('[AuthApi] /auth/account status=${e.response?.statusCode}');
      debugPrint('[AuthApi] /auth/account data=${e.response?.data}');
      throw _mapError(e);
    }
  }

  AuthException _mapError(DioException e) {
    final String? code = (e.response?.data is Map)
        ? (e.response!.data as Map)['code'] as String?
        : null;

    if (code == 'apple_relay_email') {
      return const AuthException(AuthErrorKind.appleRelayEmail);
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return const AuthException(AuthErrorKind.network);
    }
    return const AuthException(AuthErrorKind.unknown);
  }
}

@Riverpod(keepAlive: true)
AuthApi authApi(Ref ref) => AuthApi(ref.watch(dioProvider));
