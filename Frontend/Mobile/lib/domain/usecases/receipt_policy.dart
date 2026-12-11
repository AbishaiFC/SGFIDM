// Ticket FL-F5-07 — Comprobante térmico y leyenda.

enum ReceiptWidth { mm58, mm80, a4 }

class ReceiptPolicy {
  const ReceiptPolicy();

  /// Ancho por defecto 80mm.
  ReceiptWidth defaultWidth() => ReceiptWidth.mm80;

  /// Leyenda no desactivable: el comprobante es opcional y no fiscal.
  bool legendEnabled() => true;

  /// Texto de leyenda obligatorio (Specs §8.2).
  String legendText() => 'No válido como factura';

  /// A4 solo para exportaciones.
  bool isExportOnly(ReceiptWidth width) => width == ReceiptWidth.a4;

  /// Caracteres por línea aproximados según el ancho del papel.
  int charsForWidth(ReceiptWidth width) {
    switch (width) {
      case ReceiptWidth.mm58:
        return 32;
      case ReceiptWidth.mm80:
        return 42;
      case ReceiptWidth.a4:
        return 80;
    }
  }

  /// Adapta una línea al ancho: la parte por bloques si excede el papel.
  List<String> adaptLine(String line, ReceiptWidth width) {
    final maxChars = charsForWidth(width);
    if (line.length <= maxChars) return <String>[line];
    final lines = <String>[];
    for (var i = 0; i < line.length; i += maxChars) {
      final end = i + maxChars > line.length ? line.length : i + maxChars;
      lines.add(line.substring(i, end));
    }
    return lines;
  }

  /// Líneas del comprobante en el ancho dado; la leyenda obligatoria
  /// siempre cierra el documento. A4 no es imprimible en terminal.
  List<String> buildLines({
    String businessName = '',
    required String saleCode,
    required List<String> itemLines,
    required String totalLine,
    ReceiptWidth width = ReceiptWidth.mm80,
  }) {
    if (isExportOnly(width)) {
      throw ArgumentError.value(
        width,
        'width',
        'A4 solo se usa en exportaciones, no en comprobantes de terminal.',
      );
    }
    final lines = <String>[];
    if (businessName.isNotEmpty) {
      lines.addAll(adaptLine(businessName, width));
    }
    lines.addAll(adaptLine(saleCode, width));
    for (final item in itemLines) {
      lines.addAll(adaptLine(item, width));
    }
    lines.addAll(adaptLine(totalLine, width));
    lines.addAll(adaptLine(legendText(), width));
    return lines;
  }
}
