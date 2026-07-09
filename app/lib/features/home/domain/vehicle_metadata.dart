/// Metadata tipada del Risk cuando `type = vehicle`.
///
/// El backend la guarda como JSONB en `risks.metadata` y la devuelve cruda
/// en `/polizas`. Acá la tipamos sin perder los campos optativos: por la
/// regla "cero datos inventados" todo es nullable — en datos reales ingeridos
/// el `metadata` puede no traer ni siquiera `patente`.
class VehicleMetadata {
  const VehicleMetadata({
    this.patente,
    this.marca,
    this.modelo,
    this.version,
    this.year,
    this.combustible,
    this.uso,
    this.codigoPostal,
  });

  final String? patente;
  final String? marca;
  final String? modelo;
  final String? version;
  final int? year;
  final String? combustible;
  final String? uso;
  final String? codigoPostal;

  factory VehicleMetadata.fromJson(Map<String, dynamic> json) {
    return VehicleMetadata(
      patente: json['patente'] as String?,
      marca: json['marca'] as String?,
      modelo: json['modelo'] as String?,
      version: json['version'] as String?,
      year: json['year'] as int?,
      combustible: json['combustible'] as String?,
      uso: json['uso'] as String?,
      codigoPostal: json['codigo_postal'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        if (patente != null) 'patente': patente,
        if (marca != null) 'marca': marca,
        if (modelo != null) 'modelo': modelo,
        if (version != null) 'version': version,
        if (year != null) 'year': year,
        if (combustible != null) 'combustible': combustible,
        if (uso != null) 'uso': uso,
        if (codigoPostal != null) 'codigo_postal': codigoPostal,
      };
}
