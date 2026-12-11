// Ticket FL-F5-07 — Comprobante térmico y leyenda.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/usecases/receipt_policy.dart';

void main() {
  const policy = ReceiptPolicy();

  group('ReceiptPolicy', () {
    test('ancho por defecto 80mm', () {
      expect(policy.defaultWidth(), ReceiptWidth.mm80);
    });

    test('leyenda no desactivable', () {
      expect(policy.legendEnabled(), isTrue);
    });

    test('leyenda tiene texto obligatorio no fiscal', () {
      expect(policy.legendText(), 'No válido como factura');
    });

    test('A4 solo para exportaciones', () {
      expect(policy.isExportOnly(ReceiptWidth.a4), isTrue);
      expect(policy.isExportOnly(ReceiptWidth.mm80), isFalse);
      expect(policy.isExportOnly(ReceiptWidth.mm58), isFalse);
    });

    test('ancho en caracteres por papel', () {
      expect(policy.charsForWidth(ReceiptWidth.mm58), 32);
      expect(policy.charsForWidth(ReceiptWidth.mm80), 42);
      expect(policy.charsForWidth(ReceiptWidth.a4), 80);
    });

    test('adapta líneas largas partiendo por bloques al ancho', () {
      final lines = policy.adaptLine('a' * 50, ReceiptWidth.mm80);
      expect(lines, hasLength(2));
      expect(lines[0], hasLength(42));
      expect(lines[1], hasLength(8));
      expect(policy.adaptLine('corta', ReceiptWidth.mm58), ['corta']);
    });

    test('buildLines cierra con la leyenda obligatoria', () {
      final lines = policy.buildLines(
        businessName: 'Mi Negocio',
        saleCode: 'V-001',
        itemLines: const ['1 x Coca-Cola \$25'],
        totalLine: 'Total: \$25',
      );
      expect(lines, [
        'Mi Negocio',
        'V-001',
        '1 x Coca-Cola \$25',
        'Total: \$25',
        'No válido como factura',
      ]);
    });

    test('buildLines rechaza A4 en terminal', () {
      expect(
        () => policy.buildLines(
          saleCode: 'V-001',
          itemLines: const [],
          totalLine: 'Total: \$0',
          width: ReceiptWidth.a4,
        ),
        throwsArgumentError,
      );
    });
  });
}
