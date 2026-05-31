/// Conductor adicional — la vista del **titular** sobre una fila de
/// `shared_risk`: a quién le compartió un vehículo (Vehículo Compartido en UI).
///
/// Distinto de [SharedRisk] (que es la vista del invitado sobre el vehículo
/// ajeno). Acá el dato es la persona invitada, no el auto. Una clase tipada por
/// entidad, sin DTO.
class Conductor {
  const Conductor({
    required this.id,
    required this.email,
    required this.status,
    this.name,
  });

  final int id;
  final String email;

  /// Nombre con el que el titular invitó. Puede faltar en invitaciones viejas.
  final String? name;

  /// `pendiente` | `aceptado` | `expirado` | `revocado` (derivado en backend).
  final String status;

  /// Lo que se muestra primero: el nombre si está, si no el email.
  String get displayName => (name != null && name!.trim().isNotEmpty)
      ? name!.trim()
      : email;

  factory Conductor.fromJson(Map<String, dynamic> json) {
    return Conductor(
      id: json['id'] as int,
      email: json['shared_with_email'] as String,
      name: json['name'] as String?,
      status: json['status'] as String? ?? 'pendiente',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'shared_with_email': email,
        'name': name,
        'status': status,
      };
}
