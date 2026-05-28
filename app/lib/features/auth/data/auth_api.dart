import 'package:dio/dio.dart';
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
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/session',
        data: {'firebase_token': firebaseToken},
      );
      return SessionResult.fromJson(res.data!);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// Vinculación de identidad: declara el DNI para matchear al tomador.
  /// Devuelve `true` si quedó vinculada.
  Future<bool> link(String dni) async {
    try {
      await _dio.post<Map<String, dynamic>>('/auth/link', data: {'dni': dni});
      return true;
    } on DioException catch (e) {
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

  AuthException _mapError(DioException e) {
    final int? status = e.response?.statusCode;
    final String? code = (e.response?.data is Map)
        ? (e.response!.data as Map)['code'] as String?
        : null;

    if (code == 'apple_relay_email') {
      return const AuthException(AuthErrorKind.appleRelayEmail);
    }
    if (code == 'link_failed' || status == 422) {
      return const AuthException(AuthErrorKind.linkFailed);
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
