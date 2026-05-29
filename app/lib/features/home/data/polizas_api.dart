import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/dio_client.dart';
import '../domain/home_bundle.dart';

part 'polizas_api.g.dart';

/// Cliente del endpoint `GET /api/mobile/v1/polizas`.
class PolizasApi {
  PolizasApi(this._dio);

  final Dio _dio;

  Future<HomeBundle> fetchHome() async {
    final res = await _dio.get<Map<String, dynamic>>('/polizas');
    return HomeBundle.fromJson(res.data!);
  }
}

@Riverpod(keepAlive: true)
PolizasApi polizasApi(Ref ref) => PolizasApi(ref.watch(dioProvider));
