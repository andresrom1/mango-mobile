/// Tipo de documento de póliza, tal como lo expone el backend
/// (`PolicyDocumentKind`, ver doc v3 §1.3). El label es la etiqueta en español
/// que ve el cliente.
enum PolicyDocumentKind {
  poliza('poliza', 'Póliza'),
  certificado('certificado', 'Certificado de cobertura'),
  endoso('endoso', 'Endoso'),
  cupon('cupon', 'Cupón de pago'),
  circulationCard('circulation-card', 'Cédula de circulación'),
  certificadoMercosur('certificado-mercosur', 'Certificado Mercosur'),
  otro('otro', 'Otro');

  const PolicyDocumentKind(this.wire, this.label);

  /// Valor exacto que viaja en el JSON (`kind`).
  final String wire;

  /// Etiqueta para mostrar al cliente.
  final String label;

  /// Mapea el `kind` del backend. Un valor desconocido cae en [otro] en vez de
  /// romper: la app nunca debería quedarse sin abrir un documento que existe.
  static PolicyDocumentKind fromWire(String value) {
    for (final kind in PolicyDocumentKind.values) {
      if (kind.wire == value) return kind;
    }
    return PolicyDocumentKind.otro;
  }
}

/// Documento (PDF) de una póliza. Una sola clase por entidad (regla "no DTO" —
/// ver `~/.claude/memory/principle_no_dto.md`).
///
/// La [url] es una URL R2 **firmada que expira ~15 min** (doc v3 §1.3): se pide
/// al momento de abrir/descargar y **no se cachea**.
class PolicyDocument {
  const PolicyDocument({
    required this.kind,
    required this.url,
    required this.capturedAt,
  });

  final PolicyDocumentKind kind;
  final String url;
  final DateTime capturedAt;

  factory PolicyDocument.fromJson(Map<String, dynamic> json) {
    return PolicyDocument(
      kind: PolicyDocumentKind.fromWire(json['kind'] as String),
      url: json['url'] as String,
      capturedAt: DateTime.parse(json['captured_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'kind': kind.wire,
        'url': url,
        'captured_at': capturedAt.toIso8601String(),
      };
}
