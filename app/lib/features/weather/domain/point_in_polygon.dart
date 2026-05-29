/// Point-in-polygon por ray-casting (algoritmo de cruce de rayos).
///
/// Determina si un punto GPS cae dentro del polígono del aviso CAP. Es el
/// corazón del feature 4.4: corre **on-device**, el GPS nunca sale del teléfono.
///
/// Convención de coordenadas: tanto el punto como los vértices están en
/// `[lat, lon]` (igual que el polígono del payload del SMN). El algoritmo es
/// puramente cartesiano sobre (lat, lon) — para los polígonos chicos de un ACP
/// (decenas de km) la distorsión de tratar lat/lon como plano es despreciable.
library;

/// True si ([lat], [lon]) está dentro de [polygon].
///
/// [polygon] es una lista de vértices `[lat, lon]`. Se asume cerrado (primer
/// vértice = último), pero el algoritmo funciona igual si no lo está porque
/// cierra implícitamente el último segmento contra el primero.
///
/// Un punto exactamente sobre el borde puede dar true o false según el lado;
/// para alertas meteo esa ambigüedad de borde es irrelevante.
bool pointInPolygon(double lat, double lon, List<List<double>> polygon) {
  if (polygon.length < 3) return false;

  var inside = false;
  final n = polygon.length;

  for (var i = 0, j = n - 1; i < n; j = i++) {
    final latI = polygon[i][0];
    final lonI = polygon[i][1];
    final latJ = polygon[j][0];
    final lonJ = polygon[j][1];

    // ¿El rayo horizontal hacia el este desde el punto cruza el segmento i-j?
    final cruza = (lonI > lon) != (lonJ > lon) &&
        lat < (latJ - latI) * (lon - lonI) / (lonJ - lonI) + latI;

    if (cruza) inside = !inside;
  }

  return inside;
}
