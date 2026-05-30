/// Catálogo de documentos de Documentación Digital (Fase 5, spec v2 §4.1).
///
/// Las etiquetas legales y los textos están definidos con el PAS: la licencia
/// y la tarjeta de circulación son obligatorias para circular; la tarjeta verde
/// o autorización acredita quién puede manejar el auto; la póliza no es
/// obligatorio portarla pero conviene tenerla; la VTV/RTO depende de la
/// provincia. No inventamos datos del cliente — los subtítulos son textos fijos.
library;

/// Carácter legal del documento, se muestra como micro-etiqueta en el slot.
enum DocStatus {
  obligatoria,
  recomendada;

  String get label => switch (this) {
        DocStatus.obligatoria => 'Obligatoria',
        DocStatus.recomendada => 'Recomendada',
      };
}

/// Tipo de documento. Los personales no dependen del auto (la licencia es una
/// sola sin importar cuántos vehículos tenga el cliente); el resto es por auto.
enum DocKind {
  licencia,
  tarjetaVerde,
  tarjetaCirculacion,
  poliza,
  vtv;

  bool get isPersonal => this == DocKind.licencia;

  String get title => switch (this) {
        DocKind.licencia => 'Licencia de conducir',
        DocKind.tarjetaVerde => 'Tarjeta verde o autorización',
        DocKind.tarjetaCirculacion => 'Tarjeta de circulación',
        DocKind.poliza => 'Póliza',
        DocKind.vtv => 'VTV / RTO',
      };

  String get subtitle => switch (this) {
        DocKind.licencia => 'Obligatoria para circular',
        DocKind.tarjetaVerde => 'Tarjeta verde, o autorización del titular',
        DocKind.tarjetaCirculacion => 'Art. 68 · Ley 24.449',
        DocKind.poliza => 'Por si te la piden en un control',
        DocKind.vtv => 'Según tu provincia',
      };

  DocStatus get status => switch (this) {
        DocKind.poliza => DocStatus.recomendada,
        _ => DocStatus.obligatoria,
      };

  /// Slots de la sección "Personal".
  static const List<DocKind> personalKinds = [DocKind.licencia];

  /// Slots de cada sección "Vehículo", en orden de relevancia legal.
  static const List<DocKind> vehicleKinds = [
    DocKind.tarjetaVerde,
    DocKind.tarjetaCirculacion,
    DocKind.poliza,
    DocKind.vtv,
  ];

  static DocKind fromName(String name) =>
      values.firstWhere((k) => k.name == name);
}
