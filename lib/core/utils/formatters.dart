const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

/// 6 de noviembre de 2026 -> "06 nov 2026"
String formatFecha(DateTime fecha) =>
    '${fecha.day.toString().padLeft(2, '0')} ${_meses[fecha.month - 1]} ${fecha.year}';

/// 120 -> "$120.00"; sin valor -> "—"
String formatMoneda(double? valor) =>
    valor == null ? '—' : '\$${valor.toStringAsFixed(2)}';
