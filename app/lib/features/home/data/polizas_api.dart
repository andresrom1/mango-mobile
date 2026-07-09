import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/dio_client.dart';
import '../domain/home_bundle.dart';
import '../domain/policy_document.dart';

part 'polizas_api.g.dart';

/// Cliente del endpoint `GET /api/mobile/v1/polizas`.
class PolizasApi {
  PolizasApi(this._dio);

  final Dio _dio;

  Future<HomeBundle> fetchHome() async {
    try {
      debugPrint('[PolizasApi] GET /polizas');
      final res = await _dio.get<Map<String, dynamic>>('/polizas');
      debugPrint('[PolizasApi] /polizas status=${res.statusCode}');
      try {
        return HomeBundle.fromJson(res.data!);
      } catch (e, st) {
        debugPrint('[PolizasApi] /polizas parse error: $e');
        debugPrint('[PolizasApi] /polizas response data was: ${res.data}');
        debugPrint('$st');
        rethrow;
      }
    } on DioException catch (e) {
      debugPrint('[PolizasApi] /polizas DioException type=${e.type}');
      debugPrint('[PolizasApi] /polizas status=${e.response?.statusCode}');
      debugPrint('[PolizasApi] /polizas response data=${e.response?.data}');
      rethrow;
    }
  }

  /// Documentos (PDFs) de la póliza. Las URLs vienen firmadas y expiran ~15 min
  /// (doc v3 §1.3), por eso se piden recién al momento de abrir. Lista vacía si
  /// la póliza está vencida.
  Future<List<PolicyDocument>> fetchDocumentos(int polizaId) async {
    final res =
        await _dio.get<Map<String, dynamic>>('/polizas/$polizaId/documentos');
    final raw = (res.data!['documentos'] as List<dynamic>?) ?? const [];
    return raw
        .cast<Map<String, dynamic>>()
        .map(PolicyDocument.fromJson)
        .toList(growable: false);
  }
}

@Riverpod(keepAlive: true)
PolizasApi polizasApi(Ref ref) => PolizasApi(ref.watch(dioProvider));
