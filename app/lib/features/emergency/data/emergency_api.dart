import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/dio_client.dart';
import '../domain/emergency_contact.dart';
import '../domain/emergency_tracking.dart';

part 'emergency_api.g.dart';

/// Cliente REST de "Necesito Ayuda" (spec v2 §4.3).
///
/// Cubre el CRUD de contactos + Estado 1 (estoy bien), Estado 2 (necesito que
/// vengas) y Estado 4 (revocar tracking). El Estado 3 (911) es `tel:` puro en
/// la UI y, opcionalmente, un Estado 1 de aviso.
///
/// El PATCH de posición (cada 2 min) NO vive acá: lo hace el isolate del
/// foreground service con su propio cliente, porque corre fuera de Riverpod.
class EmergencyApi {
  EmergencyApi(this._dio);

  final Dio _dio;

  Future<List<EmergencyContact>> listContacts() async {
    final res = await _dio.get<Map<String, dynamic>>('/contactos-emergencia');
    final data = (res.data!['data'] as List).cast<Map<String, dynamic>>();
    return data.map(EmergencyContact.fromJson).toList();
  }

  Future<EmergencyContact> createContact(String name, String phone) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/contactos-emergencia',
      data: {'name': name, 'phone': phone},
    );
    return EmergencyContact.fromJson(res.data!);
  }

  Future<EmergencyContact> updateContact(int id, String name, String phone) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/contactos-emergencia/$id',
      data: {'name': name, 'phone': phone},
    );
    return EmergencyContact.fromJson(res.data!);
  }

  Future<void> deleteContact(int id) async {
    await _dio.delete<void>('/contactos-emergencia/$id');
  }

  /// Estado 1: avisa a los contactos con ubicación estática. No crea tracking.
  Future<void> notifyImBien(double lat, double lon) async {
    await _dio.post<Map<String, dynamic>>(
      '/emergencia/notificar',
      data: {'estado': 1, 'lat': lat, 'lon': lon},
    );
  }

  /// Estado 2: crea el tracking en tiempo real y devuelve token + url + secreto.
  Future<EmergencyTracking> startTracking(double lat, double lon) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/emergencia/notificar',
      data: {'estado': 2, 'lat': lat, 'lon': lon},
    );
    return EmergencyTracking.fromJson(res.data!);
  }

  /// Estado 4: revoca el tracking. El link público pasa a "ya no disponible".
  Future<void> revokeTracking(String token) async {
    await _dio.delete<void>('/emergencia/tracking/$token');
  }
}

@Riverpod(keepAlive: true)
EmergencyApi emergencyApi(Ref ref) => EmergencyApi(ref.watch(dioProvider));
