// Ticket FL-F5-01 — Flags de modo del negocio.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart' as catalog;
import 'package:sgfidm_mobile/domain/usecases/business_mode.dart';

void main() {
  group('BusinessModeFlags', () {
    test('modo solo por defecto', () {
      const flags = BusinessModeFlags(multipleBranches: false, hasEmployees: false);
      expect(flags.mode, BusinessMode.solo);
    });

    test('modo multi con múltiples sucursales', () {
      const flags = BusinessModeFlags(multipleBranches: true, hasEmployees: false);
      expect(flags.mode, BusinessMode.multi);
    });

    test('modo multi con empleados', () {
      const flags = BusinessModeFlags(multipleBranches: false, hasEmployees: true);
      expect(flags.mode, BusinessMode.multi);
    });

    test('autoswitch al crear 2ª sucursal', () {
      const current = BusinessModeFlags(multipleBranches: false, hasEmployees: false);
      final updated = BusinessModeFlags.onBranchCreated(current, 2);
      expect(updated.mode, BusinessMode.multi);
    });

    test('autoswitch al crear 1er empleado', () {
      const current = BusinessModeFlags(multipleBranches: false, hasEmployees: false);
      final updated = BusinessModeFlags.onEmployeeCreated(current);
      expect(updated.mode, BusinessMode.multi);
    });

    test('archivar no revierte el modo', () {
      const current = BusinessModeFlags(multipleBranches: true, hasEmployees: true);
      final updated = BusinessModeFlags.onArchive(current);
      expect(updated.mode, BusinessMode.multi);
    });

    test('no switch con 1 sucursal', () {
      const current = BusinessModeFlags(multipleBranches: false, hasEmployees: false);
      final updated = BusinessModeFlags.onBranchCreated(current, 1);
      expect(updated.mode, BusinessMode.solo);
    });

    test('puente con los flags persistidos de catalog', () {
      const persisted = catalog.BusinessModeFlags(
        sucursalesMultiples: true,
        empleadosRegistrados: false,
      );
      final flags = BusinessModeFlags.fromCatalog(persisted);
      expect(flags.multipleBranches, isTrue);
      expect(flags.hasEmployees, isFalse);
      expect(flags.mode, BusinessMode.multi);

      final roundTrip = flags.toCatalog();
      expect(roundTrip.sucursalesMultiples, isTrue);
      expect(roundTrip.empleadosRegistrados, isFalse);
      expect(
        BusinessModeFlags.fromCatalog(
          const catalog.BusinessModeFlags(
            sucursalesMultiples: false,
            empleadosRegistrados: false,
          ),
        ).mode,
        BusinessMode.solo,
      );
    });

    test('autoswitch de sucursal no revierte empleados ya registrados', () {
      const current = BusinessModeFlags(multipleBranches: false, hasEmployees: true);
      final updated = BusinessModeFlags.onBranchCreated(current, 2);
      expect(updated.multipleBranches, isTrue);
      expect(updated.hasEmployees, isTrue);
      expect(updated.toCatalog().empleadosRegistrados, isTrue);
    });
  });
}
