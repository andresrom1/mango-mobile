/// Productor Asesor de Seguros — bloque único en la Home.
///
/// Un cliente tiene **un** PAS asignado ("asesor dedicado", spec v2 §1).
/// En riesgos compartidos el PAS visible es el del titular, no el propio
/// (ver [SharedRisk.pasDelTitular]).
class Pas {
  const Pas({
    required this.id,
    required this.name,
    required this.matricula,
    required this.phone,
    this.avatarUrl,
  });

  final int id;
  final String name;

  /// Nullables: el backend los deriva del User del PAS (`pasMatricula()` /
  /// `pasPhone()`), que en datos reales puede no tenerlos cargados. Regla
  /// "cero datos inventados": si no vienen, la UI no los muestra.
  final String? matricula;
  final String? phone;
  final String? avatarUrl;

  factory Pas.fromJson(Map<String, dynamic> json) {
    return Pas(
      id: json['id'] as int,
      name: json['name'] as String,
      matricula: json['matricula'] as String?,
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'matricula': matricula,
        'phone': phone,
        'avatar_url': avatarUrl,
      };

  /// Phone normalizado para `wa.me/` — sin `+` ni separadores. Null si el PAS
  /// no tiene teléfono cargado (no hay canal de WhatsApp que abrir).
  String? get waMePhone => phone?.replaceAll(RegExp(r'[^0-9]'), '');
}
