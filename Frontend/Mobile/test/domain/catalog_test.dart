// Ticket FL-F1-03 — modelos de organización y catálogo.
// Datos tomados de assets/data/seed.json (FL-F1-01).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';

Map<String, dynamic> _seed() => json.decode(
      File('assets/data/seed.json').readAsStringSync(),
    ) as Map<String, dynamic>;

Map<String, dynamic> _first(Map<String, dynamic> seed, String resource) =>
    (seed[resource] as List<dynamic>).first as Map<String, dynamic>;

void main() {
  test('BusinessModeFlags modela las cuatro etiquetas de §1.6', () {
    const independiente = BusinessModeFlags(sucursalesMultiples: false, empleadosRegistrados: false);
    const conSucursales = BusinessModeFlags(sucursalesMultiples: true, empleadosRegistrados: false);
    const conEmpleados = BusinessModeFlags(sucursalesMultiples: false, empleadosRegistrados: true);
    const ambos = BusinessModeFlags(sucursalesMultiples: true, empleadosRegistrados: true);

    expect(independiente.label, 'Independiente');
    expect(conSucursales.label, 'Con sucursales');
    expect(conEmpleados.label, 'Con empleados');
    expect(ambos.label, 'Con sucursales y empleados');

    final Business negocio = Business.fromJson(_first(_seed(), 'business'));
    expect(negocio.flags.sucursalesMultiples, isTrue);
    expect(negocio.flags.empleadosRegistrados, isTrue);
    expect(negocio.implicitBranchCode, 'SUC-001');
    expect(negocio.state, BusinessState.operational);
  });

  test('SecurityConfig prohíbe el cierre automático de caja huérfana', () {
    final BusinessSettings settings = BusinessSettings.fromJson(_first(_seed(), 'settings'));
    final SecurityConfig security = settings.security;

    expect(security.autoCloseOrphanCash, isFalse);
    expect(security.posInactivityMinutes, 15);
    expect(security.pinLength, 6);
    expect(security.maxFailedAttempts, 5);
    expect(security.orphanCashNotifyAfterHours, 2);
    expect(security.orphanCashInterventionAfterHours, 24);
    expect(security.orphanCashEscalateAfterHours, 48);
    expect(security.auditRetentionMonths, 12);
  });

  test('Comprobante térmico por defecto y leyenda no fiscal', () {
    final BusinessSettings settings = BusinessSettings.fromJson(_first(_seed(), 'settings'));
    expect(settings.receipt.format, ReceiptFormats.thermal80);
    expect(settings.receipt.legendEnabled, isTrue);
    expect(settings.receipt.nonFiscalLegend, 'No válido como factura');
  });

  test('Sucursal implícita y método de pago en efectivo afectan caja', () {
    final Map<String, dynamic> seed = _seed();
    final Branch branch = Branch.fromJson(_first(seed, 'branches'));
    final PaymentMethod cash = PaymentMethod.fromJson(_first(seed, 'payment-methods'));
    final PaymentMethod card = (seed['payment-methods'] as List<dynamic>)
        .map((dynamic p) => PaymentMethod.fromJson((p as Map).cast<String, dynamic>()))
        .firstWhere((PaymentMethod p) => p.name == 'Tarjeta');

    expect(branch.isImplicit, isTrue);
    expect(branch.priceOverrides, isEmpty);
    expect(cash.affectsCash, isTrue);
    expect(card.affectsCash, isFalse);
  });

  test('Producto sin costo y precio/costo opcional', () {
    final Map<String, dynamic> seed = _seed();
    final Product product = Product.fromJson(_first(seed, 'products'));

    expect(product.code, 'PROD-018');
    expect(product.salePrice, 185);
    expect(product.hasCost, isFalse);
    expect(product.stockState, StockStates.conStock);
    expect(product.activo, isTrue);

    final Product conCosto = Product.fromJson(<String, dynamic>{
      ..._first(seed, 'products'),
      'acquisitionCost': 120.5,
    });
    expect(conCosto.hasCost, isTrue);
    expect(conCosto.acquisitionCost, 120.5);
    expect(Product.fromJson(conCosto.toJson()).hasCost, isTrue);
  });

  test('Categoría, historial de precio y existencias por sucursal', () {
    final Map<String, dynamic> seed = _seed();

    final ProductCategory category = ProductCategory.fromJson(_first(seed, 'categories'));
    expect(category.activeProductsCount, 2);
    expect(category.activo, isTrue);

    final PriceHistoryEntry history = PriceHistoryEntry.fromJson(_first(seed, 'price-history'));
    expect(history.field, PriceHistoryField.salePrice);
    expect(history.previousValue, 175);
    expect(history.newValue, 185);
    expect(PriceHistoryEntry.fromJson(history.toJson()).field, PriceHistoryField.salePrice);

    final Stock stock = Stock.fromJson(_first(seed, 'stock'));
    expect(stock.branchCode, 'SUC-001');
    expect(stock.quantity, 18);
    expect(stock.minimumStock, 5);
  });
}
