import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/dio_client.dart';
import '../domain/claim_report.dart';

part 'claim_api.g.dart';

/// Cliente de `POST /api/mobile/v1/siniestro`.
///
/// El endpoint resuelve el PAS y dispara el aviso (WhatsApp real es TODO del
/// backend). Rate-limit `5,1` del lado del server; la app además bloquea por
/// 48hs en `ClaimLockStore`.
class ClaimApi {
  ClaimApi(this._dio);

  final Dio _dio;

  Future<ClaimReport> reportClaim() async {
    final res = await _dio.post<Map<String, dynamic>>('/siniestro');
    return ClaimReport.fromJson(res.data!);
  }
}

@Riverpod(keepAlive: true)
ClaimApi claimApi(Ref ref) => ClaimApi(ref.watch(dioProvider));
