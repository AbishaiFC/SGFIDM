// Ticket FL-F5-09 — Permiso de exportación y límite.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/usecases/export_policy.dart';

void main() {
  const policy = ExportPolicy();

  group('ExportPolicy', () {
    test('permiso requerido', () {
      expect(policy.requiredPermission(), 'report.export');
    });

    test('límite 50000 filas', () {
      expect(policy.maxRows(), 50000);
    });

    test('excede límite', () {
      expect(policy.exceedsLimit(49999), isFalse);
      expect(policy.exceedsLimit(50000), isFalse);
      expect(policy.exceedsLimit(50001), isTrue);
      expect(policy.isWithinLimit(50000), isTrue);
      expect(policy.isWithinLimit(50001), isFalse);
    });

    test('rechaza la exportación sin el permiso requerido', () {
      expect(policy.hasRequiredPermission({'report.export'}), isTrue);
      expect(policy.hasRequiredPermission({'report.view'}), isFalse);
      expect(policy.hasRequiredPermission(const <String>{}), isFalse);
    });

    test('retención metadatos 90 días', () {
      expect(policy.metadataRetentionDays(), 90);
      final now = DateTime(2026, 12, 11, 8, 30);
      expect(policy.metadataCutoff(now), DateTime(2026, 9, 12, 8, 30));
      expect(
        policy.isMetadataRetained(DateTime(2026, 9, 12, 8, 30), now),
        isTrue,
        reason: 'el metadato exactamente en el corte aún se retiene',
      );
      expect(
        policy.isMetadataRetained(DateTime(2026, 9, 12, 8, 29, 59), now),
        isFalse,
      );
      expect(policy.isMetadataRetained(now, now), isTrue);
    });

    test('los archivos exportados no se conservan permanentemente', () {
      expect(policy.keepsExportedFilesPermanently(), isFalse);
    });
  });
}
