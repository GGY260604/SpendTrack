// lib/core/utils/csv_utils.dart
//
// Simple CSV generator (no external package)
//
// Supports:
// - Strings / numbers / null
// - Escaping quotes
// - Wrapping fields that contain commas/newlines/quotes in double quotes

String toCsv(List<List<dynamic>> rows) {
  final buffer = StringBuffer();

  for (int r = 0; r < rows.length; r++) {
    final row = rows[r];

    for (int c = 0; c < row.length; c++) {
      final field = row[c];
      final text = _escapeCsvField(field);

      buffer.write(text);
      if (c != row.length - 1) buffer.write(',');
    }

    // New line after each row
    if (r != rows.length - 1) buffer.writeln();
  }

  return buffer.toString();
}

String _escapeCsvField(dynamic value) {
  if (value == null) return '';

  // Convert to string
  String s = value.toString();

  // CSV escaping rules:
  // - If field contains comma, newline, or double quote -> wrap with quotes
  // - Double quotes inside field must be doubled: " -> ""
  final needsQuotes =
      s.contains(',') ||
      s.contains('\n') ||
      s.contains('\r') ||
      s.contains('"');

  if (s.contains('"')) {
    s = s.replaceAll('"', '""');
  }

  if (needsQuotes) {
    s = '"$s"';
  }

  return s;
}
