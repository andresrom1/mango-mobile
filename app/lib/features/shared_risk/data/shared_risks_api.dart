import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/dio_client.dart';
import '../domain/conductor.dart';

part 'shared_risks_api.g.dart';

/// Cliente REST de Vehículo Compartido (`shared_risk` — spec v2 §4.6).
///
/// Lado titular: listar conductores con acceso, invitar (nombre + email),
/// revocar. Lado invitado: auto-revocarse de un vehículo compartido
/// ("Quitar vehículo"), por `risk_id`.
///
/// Modelo sin aceptación: invitar por email ya habilita el acceso del invitado
/// (la llave es su email verificado por OAuth). No hay endpoint de "aceptar".
class SharedRisksApi {
  SharedRisksApi(this._dio);

  final Dio _dio;

  /// Conductores con acceso a la póliza (titular). Excluye revocados.
  Future<List<Conductor>> listConductores(int polizaId) async {
    final res =
        await _dio.get<Map<String, dynamic>>('/shared-risks/$polizaId');
    final data = (res.data!['data'] as List).cast<Map<String, dynamic>>();
    return data.map(Conductor.fromJson).toList();
  }

  /// Invita a alguien al vehículo de [polizaId]. Idempotente por email.
  Future<Conductor> invitar({
    required int polizaId,
    required String email,
    required String name,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/shared-risks/invitar',
      data: {
        'poliza_id': polizaId,
        'shared_with_email': email,
        'name': name,
      },
    );
    return Conductor.fromJson(res.data!);
  }

  /// El titular revoca el acceso de un conductor.
  Future<void> revocar(int polizaId, int conductorId) async {
    await _dio.delete<void>('/shared-risks/$polizaId/$conductorId');
  }

  /// El invitado se desacopla a sí mismo de un vehículo compartido (por risk).
  Future<void> quitarVehiculo(int riskId) async {
    await _dio.delete<void>('/shared-risks/mias/$riskId');
  }
}

@Riverpod(keepAlive: true)
SharedRisksApi sharedRisksApi(Ref ref) => SharedRisksApi(ref.watch(dioProvider));
