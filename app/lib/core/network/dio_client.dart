import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_service.dart';
import '../config/env_config.dart';
import '../storage/secure_token_store.dart';

part 'dio_client.g.dart';

/// Dio configurado para el backend mobile, con el [AuthInterceptor].
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: EnvConfig.mobileApiUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: {...EnvConfig.defaultHeaders},
    ),
  );
  dio.interceptors.add(AuthInterceptor(ref));
  return dio;
}

/// Agrega el Sanctum token a cada request y maneja refresh-on-401:
/// pide un ID Token fresco a Firebase, re-llama a `/auth/session`, guarda el
/// nuevo Sanctum token y reintenta el request original una sola vez. Si la
/// re-autenticación falla, cierra la sesión (spec v2 §Ciclo de vida del token).
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._ref);

  final Ref _ref;

  static const String _retriedFlag = 'mango_retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _ref.read(secureTokenStoreProvider).readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions request = err.requestOptions;
    final bool alreadyRetried = request.extra[_retriedFlag] == true;
    final bool isSessionCall = request.path.endsWith('/auth/session');

    // Solo intervenimos en 401 que no sea del propio refresh ni un reintento.
    if (err.response?.statusCode != 401 || alreadyRetried || isSessionCall) {
      return handler.next(err);
    }

    try {
      final String newToken = await _refreshSession();

      request.extra[_retriedFlag] = true;
      request.headers['Authorization'] = 'Bearer $newToken';

      // Reintento con un Dio limpio (sin este interceptor) para no recursar.
      final Response<dynamic> response = await Dio().fetch<dynamic>(request);
      return handler.resolve(response);
    } catch (_) {
      await _onAuthFailure();
      return handler.next(err);
    }
  }

  /// Refresca el ID Token de Firebase y obtiene un Sanctum token nuevo.
  Future<String> _refreshSession() async {
    final String idToken = await _ref.read(authServiceProvider).getFreshIdToken();

    final Dio bare = Dio(
      BaseOptions(
        baseUrl: EnvConfig.mobileApiUrl,
        headers: {...EnvConfig.defaultHeaders},
      ),
    );
    final Response<Map<String, dynamic>> res = await bare.post<Map<String, dynamic>>(
      '/auth/session',
      data: {'firebase_token': idToken},
    );

    final String token = res.data!['sanctum_token'] as String;
    await _ref.read(secureTokenStoreProvider).writeToken(token);
    return token;
  }

  Future<void> _onAuthFailure() async {
    await _ref.read(secureTokenStoreProvider).clear();
    try {
      await _ref.read(authServiceProvider).signOut();
    } finally {
      _ref.read(authControllerProvider.notifier).markLoggedOut();
    }
  }
}
