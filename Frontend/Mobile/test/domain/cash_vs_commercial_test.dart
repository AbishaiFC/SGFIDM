// Ticket FL-F5-06 — Ingreso comercial vs flujo de efectivo.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart' as catalog;
import 'package:sgfidm_mobile/domain/usecases/cash_vs_commercial.dart';

catalog.PaymentMethod _method(String code, String name, {bool isCash = false}) =>
    catalog.PaymentMethod(
      code: code,
      name: name,
      isCash: isCash,
      affectsCash: isCash,
      globalEnabled: true,
      activo: true,
      createdAt: '2026-12-07T09:00:00.000Z',
    );

void main() {
  const policy = CashVsCommercial();

  group('CashVsCommercial', () {
    test('venta en efectivo = flujo de efectivo', () {
      expect(policy.isCashFlow(PaymentMethod.cash), isTrue);
    });

    test('venta con tarjeta = sin flujo de efectivo', () {
      expect(policy.isCashFlow(PaymentMethod.card), isFalse);
    });

    test('toda venta es ingreso comercial', () {
      expect(policy.isCommercialIncome(PaymentMethod.cash), isTrue);
      expect(policy.isCommercialIncome(PaymentMethod.card), isTrue);
    });

    test('tarjeta no suma efectivo', () {
      expect(policy.cashFlow(100, PaymentMethod.card), 0.0);
      expect(policy.commercialIncome(100, PaymentMethod.card), 100.0);
    });

    test('efectivo suma ambos', () {
      expect(policy.cashFlow(100, PaymentMethod.cash), 100.0);
      expect(policy.commercialIncome(100, PaymentMethod.cash), 100.0);
    });

    test('montos en cero para los tres métodos', () {
      for (final method in PaymentMethod.values) {
        expect(policy.commercialIncome(0, method), 0.0, reason: '$method');
        expect(policy.cashFlow(0, method), 0.0, reason: '$method');
        expect(policy.isCommercialIncome(method), isTrue, reason: '$method');
      }
      expect(policy.isCashFlow(PaymentMethod.transfer), isFalse);
      expect(policy.cashFlow(100, PaymentMethod.transfer), 0.0);
      expect(policy.commercialIncome(100, PaymentMethod.transfer), 100.0);
    });

    test('el ingreso se cuenta una sola vez por medida', () {
      // Tarjeta: ingreso comercial 100 y flujo de efectivo 0; sumar ambas
      // medidas duplicaría la venta, por eso el flujo no suma al saldo.
      expect(policy.commercialIncome(100, PaymentMethod.card), 100.0);
      expect(policy.cashFlow(100, PaymentMethod.card), 0.0);
      expect(policy.commercialIncome(100, PaymentMethod.transfer), 100.0);
      expect(policy.cashFlow(100, PaymentMethod.transfer), 0.0);
    });

    test('kindOf clasifica métodos del catálogo', () {
      expect(
        CashVsCommercial.kindOf(_method('EFE', 'Efectivo', isCash: true)),
        PaymentMethod.cash,
      );
      expect(
        CashVsCommercial.kindOf(_method('TAR', 'Tarjeta')),
        PaymentMethod.card,
      );
      expect(
        CashVsCommercial.kindOf(_method('TRF', 'Transferencia')),
        PaymentMethod.transfer,
      );
      expect(
        policy.isCashFlow(
          CashVsCommercial.kindOf(_method('EFE', 'Efectivo', isCash: true)),
        ),
        isTrue,
      );
      expect(
        policy.isCashFlow(
          CashVsCommercial.kindOf(_method('TAR', 'Tarjeta')),
        ),
        isFalse,
      );
    });
  });
}
