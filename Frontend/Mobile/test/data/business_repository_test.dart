// Ticket FL-F1-08 — Repositorio de negocio y configuración.
// Refs: Docs/01-Specs/Specs_v2.3.md §1.6, §13.2.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/business_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('HttpBusinessRepository implementa el contrato BusinessRepository', () {
    final BusinessRepository repo = HttpBusinessRepository(
      apiClient: ApiClient(),
    );
    expect(repo, isA<BusinessRepository>());
  });

  test(
    'SUC-001 implícita siempre disponible y protegida contra archivado',
    () async {
      final BusinessRepository repo = HttpBusinessRepository(
        apiClient: ApiClient(),
      );

      final Business business = await repo.getBusiness();
      expect(business.implicitBranchCode, 'SUC-001');
      expect(business.flags.label, 'Con sucursales y empleados');

      final Branch implicitBranch = await repo.getImplicitBranch();
      expect(implicitBranch.code, 'SUC-001');
      expect(implicitBranch.isImplicit, isTrue);
      expect(implicitBranch.activo, isTrue);

      final List<Branch> branches = await repo.listBranches();
      expect(branches, hasLength(3));
      expect(await repo.getBranch('SUC-999'), isNull);

      await expectLater(
        repo.archiveBranch('SUC-001'),
        throwsA(
          isA<BusinessException>().having(
            (BusinessException e) => e.code,
            'code',
            BusinessErrorCode.cannotArchiveImplicitBranch,
          ),
        ),
      );
    },
  );

  test('Flags de modo son persistentes al crear y archivar sucursales (§1.6 / E20)', () async {
    final ApiClient api = ApiClient(
      seedLoader: () async => <String, dynamic>{
        'business': <Map<String, dynamic>>[
          <String, dynamic>{
            'code': 'BUS-001',
            'name': 'Mi negocio',
            'currency': 'MXN',
            'currencyLocked': false,
            'flags': <String, dynamic>{
              'sucursalesMultiples': false,
              'empleadosRegistrados': false,
            },
            'state': 'operational',
            'implicitBranchCode': 'SUC-001',
            'createdAt': '2026-12-07T09:00:00.000Z',
          },
        ],
        'branches': <Map<String, dynamic>>[
          <String, dynamic>{
            'code': 'SUC-001',
            'name': 'Principal',
            'isImplicit': true,
            'disabledPaymentMethods': <String>[],
            'priceOverrides': <String, num>{},
            'activo': true,
            'createdAt': '2026-12-07T09:00:00.000Z',
          },
        ],
      },
    );
    final BusinessRepository repo = HttpBusinessRepository(apiClient: api);

    expect((await repo.getBusiness()).flags.sucursalesMultiples, isFalse);

    // Crear la segunda sucursal activa automáticamente `sucursalesMultiples`.
    final Branch second = await repo.createBranch(name: 'Norte');
    expect(second.code, 'SUC-002');
    expect((await repo.getBusiness()).flags.sucursalesMultiples, isTrue);

    // Con 2+ sucursales activas no se puede desactivar `sucursalesMultiples`.
    await expectLater(
      repo.updateModeFlags(
        const BusinessModeFlags(
          sucursalesMultiples: false,
          empleadosRegistrados: false,
        ),
      ),
      throwsA(
        isA<BusinessException>().having(
          (BusinessException e) => e.code,
          'code',
          BusinessErrorCode.invalidModeTransition,
        ),
      ),
    );

    // E20: archivar hasta quedar una activa mantiene `sucursalesMultiples: true`.
    final Branch archived = await repo.archiveBranch(second.code);
    expect(archived.activo, isFalse);
    expect(await repo.listBranches(activeOnly: true), hasLength(1));
    expect((await repo.getBusiness()).flags.sucursalesMultiples, isTrue);

    // Con una sola activa sí se permite actualizar manualmente otro flag.
    final Business updated = await repo.updateModeFlags(
      const BusinessModeFlags(
        sucursalesMultiples: true,
        empleadosRegistrados: true,
      ),
    );
    expect(updated.flags.empleadosRegistrados, isTrue);
  });

  test(
    'Settings y ReceiptConfig usan 80 mm por defecto y validan formatos',
    () async {
      final BusinessRepository repo = HttpBusinessRepository(
        apiClient: ApiClient(),
      );

      final BusinessSettings settings = await repo.getSettings();
      expect(settings.receipt.format, ReceiptFormats.thermal80);
      expect(settings.security.autoCloseOrphanCash, isFalse);

      final ReceiptConfig defaultReceipt = await repo.getReceiptConfig();
      expect(defaultReceipt.format, 'thermal-80');
      expect(defaultReceipt.legendEnabled, isTrue);

      final ReceiptConfig updated = await repo.updateReceiptConfig(
        const ReceiptConfig(
          format: ReceiptFormats.thermal58,
          issuerName: 'Mi negocio',
          nonFiscalLegend: 'No válido como factura',
          legendEnabled: true,
        ),
      );
      expect(updated.format, ReceiptFormats.thermal58);
      expect((await repo.getReceiptConfig()).format, ReceiptFormats.thermal58);

      await expectLater(
        repo.updateReceiptConfig(
          const ReceiptConfig(
            format: 'letter-custom',
            issuerName: 'Mi negocio',
            nonFiscalLegend: 'No válido como factura',
            legendEnabled: true,
          ),
        ),
        throwsA(
          isA<BusinessException>().having(
            (BusinessException e) => e.code,
            'code',
            BusinessErrorCode.invalidReceiptFormat,
          ),
        ),
      );
    },
  );

  test('Lista y actualiza métodos de pago desde la semilla', () async {
    final BusinessRepository repo = HttpBusinessRepository(
      apiClient: ApiClient(),
    );

    final List<PaymentMethod> methods = await repo.listPaymentMethods(
      activeOnly: true,
    );
    expect(methods, hasLength(3));
    expect(methods.first.isCash, isTrue);

    final PaymentMethod updated = await repo.updatePaymentMethod(
      'MP-002',
      globalEnabled: false,
    );
    expect(updated.code, 'MP-002');
    expect(updated.globalEnabled, isFalse);
  });
}
