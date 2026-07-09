/// Respuesta de `POST /api/mobile/v1/siniestro`.
///
/// El backend resuelve el PAS a notificar (titular → fallback shared_risk de
/// mayor sum_asegurada) y devuelve sus datos + `notified_at`. La app guarda
/// estos campos en el lock local de 48hs para poder pintar Estado B aunque
/// cambie el cache de `/polizas` (p. ej. si el cliente abre la app sin red).
class ClaimReport {
  const ClaimReport({
    required this.pasName,
    required this.pasPhone,
    required this.notifiedAt,
  });

  final String pasName;

  /// Nullable: el backend deriva el teléfono del User del PAS, que en datos
  /// reales puede no estar cargado (mismo criterio que [Pas.phone]). Si no
  /// viene, Estado B no ofrece el botón de llamada — nunca inventamos un
  /// teléfono ni crasheamos el parseo (regla "cero datos inventados").
  final String? pasPhone;
  final DateTime notifiedAt;

  factory ClaimReport.fromJson(Map<String, dynamic> json) {
    // `pas` incompleto (sin phone, sin name) NO debe reventar el parseo: el
    // aviso salió bien del lado del backend; la falta de datos es del registro
    // del PAS, no un fallo del envío. Toleramos nulos igual que el modelo `Pas`
    // del Home, para no caer en el catch genérico ("Algo se cortó").
    final pas = json['pas'] as Map<String, dynamic>? ?? const {};
    return ClaimReport(
      pasName: pas['name'] as String? ?? '',
      pasPhone: pas['phone'] as String?,
      notifiedAt: DateTime.parse(json['notified_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'pas_name': pasName,
        'pas_phone': pasPhone,
        'notified_at': notifiedAt.toIso8601String(),
      };
}
