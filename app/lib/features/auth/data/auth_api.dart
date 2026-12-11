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
      final response = await _dio.delete<void>('/auth/account');
      if (response.statusCode != 204) {
        throw const AuthException(AuthErrorKind.unknown);
      }
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> registerNotificationInstallation(String audience, String token) async {
    await _dio.put<void>(
      '/auth/notification-installation',
      data: {'audience': audience, 'token': token},
    );
  }

  Future<void> unregisterNotificationInstallation(String audience) async {
    await _dio.delete<void>('/auth/notification-installation/$audience');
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
