/// Contacto de confianza para "Necesito Ayuda" (spec v2 §4.3).
///
/// Viven en el backend (no en el device): el backend los necesita para
/// dispatchar los WhatsApp al momento del evento. Máx 3 por cuenta (constraint
/// del backend). Una sola clase tipada por entidad — sin DTO (regla global).
class EmergencyContact {
  const EmergencyContact({this.id, required this.name, required this.phone});

  /// null cuando todavía no se persistió en el backend.
  final int? id;
  final String name;

  /// Número de WhatsApp en formato E.164 (`+` + dígitos).
  final String phone;

  /// Máximo de contactos por cuenta (espeja el constraint del backend).
  static const int maxPerAccount = 3;

  /// Validación E.164 que espeja la regex del backend
  /// (`EmergencyContactsController::PHONE_REGEX`): `+` seguido de 7..15 dígitos,
  /// el primero distinto de 0. No usamos libphonenumber a propósito: el backend
  /// ya valida con la misma regla y no queremos sumar peso/deps.
  static final RegExp phonePattern = RegExp(r'^\+[1-9]\d{6,14}$');

  static bool isValidPhone(String phone) => phonePattern.hasMatch(phone);

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'] as int?,
      name: json['name'] as String,
      phone: json['phone'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'name': name,
        'phone': phone,
      };

  EmergencyContact copyWith({int? id, String? name, String? phone}) {
    return EmergencyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
    );
  }
}
