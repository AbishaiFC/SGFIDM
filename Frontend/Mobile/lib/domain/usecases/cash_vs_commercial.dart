// Ticket FL-F5-06 — Ingreso comercial vs flujo de efectivo.

import 'package:sgfidm_mobile/domain/entities/catalog.dart' as catalog;

enum PaymentMethod { cash, card, transfer }

class CashVsCommercial {
  const CashVsCommercial();

  /// Clasifica un método de pago del catálogo: efectivo si mueve caja;
  /// en caso contrario se distingue tarjeta por código/nombre y el resto
  /// se trata como transferencia. Para flujo de efectivo, tarjeta y
  /// transferencia equivalen (sin suma al saldo físico).
  static PaymentMethod kindOf(catalog.PaymentMethod method) {
    if (method.isCash) return PaymentMethod.cash;
    final hint = '${method.code} ${method.name}'.toUpperCase();
    if (hint.contains('TAR')) return PaymentMethod.card;
    return PaymentMethod.transfer;
  }

  /// Venta con tarjeta = ingreso comercial sin efectivo.
  bool isCashFlow(PaymentMethod method) =>
      method == PaymentMethod.cash;

  /// Venta en efectivo = ambos (comercial + efectivo).
  bool isCommercialIncome(PaymentMethod method) => true;

  /// Nunca sumar ambos.
  double commercialIncome(double amount, PaymentMethod method) => amount;

  double cashFlow(double amount, PaymentMethod method) =>
      method == PaymentMethod.cash ? amount : 0.0;
}
