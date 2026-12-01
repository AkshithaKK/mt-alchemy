/// Builds RFC 4180 style CSV text: fields containing a comma, quote or line
/// break are wrapped in quotes, and quotes inside them are doubled. Lines end
/// with CRLF so the file opens cleanly in Excel and Numbers.
String buildCsv(List<String> header, List<List<Object?>> rows) {
  String cell(Object? v) {
    final s = v?.toString() ?? '';
    // Guard against spreadsheet formula injection from user-entered names.
    final safe = s.startsWith(RegExp(r'[=+\-@]')) ? "'$s" : s;
    final needsQuotes = safe.contains(RegExp(r'[",\r\n]'));
    return needsQuotes ? '"${safe.replaceAll('"', '""')}"' : safe;
  }

  final lines = [
    header.map(cell).join(','),
    for (final r in rows) r.map(cell).join(','),
  ];
  return '${lines.join('\r\n')}\r\n';
}
