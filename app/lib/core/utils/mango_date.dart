/// Helpers de fecha del sistema NOIR. Port de `mango-tokens.jsx`.
///
/// Formato argentino: día.mes.año con puntos ("26.05.2026"). Las comparaciones
/// son date-only (se truncan horas) para que "días restantes" sea estable.
library;

const List<String> _monthsShort = [
  'ENE', 'FEB', 'MAR', 'ABR', 'MAY', 'JUN',
  'JUL', 'AGO', 'SEP', 'OCT', 'NOV', 'DIC',
];

const List<String> _monthsLong = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// "26.05.2026"
String fmtDateDots(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';

/// Días desde hoy hasta [target] (date-only). Negativo si ya pasó.
int daysUntil(DateTime target) {
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime t = DateTime(target.year, target.month, target.day);
  return t.difference(today).inDays;
}

/// "MAY" (short) o "mayo" (long). [month] es 1-12.
String monthName(int month, {bool short = true}) {
  final List<String> table = short ? _monthsShort : _monthsLong;
  return table[month - 1];
}

/// Normaliza espacios en una patente, sin separadores decorativos.
String spacedPatente(String p) => p.replaceAll(RegExp(r'\s+'), ' ').trim();

/// Formato de pesos argentinos sin decimales: `$14.200.000`. Punto como
/// separador de miles, sin centavos (las pólizas se muestran en enteros).
String fmtArs(num value) {
  final int entero = value.round();
  final String raw = entero.toString();
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < raw.length; i++) {
    final int fromRight = raw.length - i;
    if (i > 0 && fromRight % 3 == 0) out.write('.');
    out.write(raw[i]);
  }
  return '\$$out';
}
