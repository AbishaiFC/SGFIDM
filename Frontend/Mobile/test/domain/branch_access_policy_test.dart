// Ticket FL-F5-03 — Estado vacío T39 por sin sucursal.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/usecases/branch_access_policy.dart';

void main() {
  const policy = BranchAccessPolicy();

  group('BranchAccessPolicy', () {
    test('bloquea POS sin sucursal', () {
      expect(policy.isBlocked('pos', false), isTrue);
    });

    test('bloquea Caja sin sucursal', () {
      expect(policy.isBlocked('cash', false), isTrue);
    });

    test('bloquea Inventario sin sucursal', () {
      expect(policy.isBlocked('inventory', false), isTrue);
    });

    test('permite módulos con sucursal', () {
      expect(policy.isBlocked('pos', true), isFalse);
      expect(policy.isBlocked('cash', true), isFalse);
      expect(policy.isBlocked('inventory', true), isFalse);
    });

    test('módulos no restringidos no se bloquean', () {
      expect(policy.isBlocked('home', false), isFalse);
      expect(policy.isBlocked('products', false), isFalse);
    });

    test('mensaje de estado vacío estándar T39', () {
      expect(
        policy.emptyMessage('pos'),
        'Sin sucursal asignada. Contacta al Administrador para que '
        'configure tu acceso operativo',
      );
      expect(
        policy.emptyMessage('inventory'),
        BranchAccessPolicy.noBranchMessage,
      );
    });
  });
}
