import '../domain/emergency_contact.dart';
import '../domain/emergency_tracking.dart';

/// Estado de "Necesito Ayuda" (spec v2 §4.3).
///
/// No modelamos los 4 "estados" del spec como estados de pantalla: son acciones
/// del usuario. Lo único persistente es si hay un tracking activo (Estado 2) o
/// no. Una sola data class inmutable, sin DTO.
class EmergencyData {
  const EmergencyData({required this.contacts, this.activeTracking});

  final List<EmergencyContact> contacts;

  /// Tracking del Estado 2 en curso; null si no estamos compartiendo ubicación.
  final EmergencyTracking? activeTracking;

  bool get isSharing => activeTracking != null;
  bool get hasContacts => contacts.isNotEmpty;
  bool get canAddContact => contacts.length < EmergencyContact.maxPerAccount;

  EmergencyData copyWith({
    List<EmergencyContact>? contacts,
    EmergencyTracking? activeTracking,
    bool clearTracking = false,
  }) {
    return EmergencyData(
      contacts: contacts ?? this.contacts,
      activeTracking:
          clearTracking ? null : (activeTracking ?? this.activeTracking),
    );
  }
}
