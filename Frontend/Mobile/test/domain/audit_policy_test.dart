// Ticket FL-F5-08 — Auditoría de eventos sensibles.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/usecases/audit_policy.dart';

void main() {
  const policy = AuditPolicy();

  group('AuditPolicy', () {
    test('eventos sensibles', () {
      expect(policy.isSensitive(AuditEventType.priceChange), isTrue);
      expect(policy.isSensitive(AuditEventType.adjustment), isTrue);
      expect(policy.isSensitive(AuditEventType.permissionChange), isTrue);
    });

    test('otros eventos no sensibles', () {
      expect(policy.isSensitive(AuditEventType.other), isFalse);
    });

    test('retención 12 meses', () {
      expect(policy.retentionMonths(), 12);
    });

    test('catálogo cerrado: solo precio, ajuste y permisos son sensibles', () {
      expect(AuditPolicy.sensitiveEvents, {
        AuditEventType.priceChange,
        AuditEventType.adjustment,
        AuditEventType.permissionChange,
      });
      expect(AuditPolicy.sensitiveEvents, hasLength(3));
      for (final type in AuditEventType.values) {
        expect(
          policy.recordsValueDiff(type),
          policy.isSensitive(type),
          reason: 'cada valor del enum debe decidir el diff B13',
        );
      }
    });

    test('valueDiffFor incluye anterior/nuevo solo en sensibles', () {
      for (final type in AuditPolicy.sensitiveEvents) {
        expect(
          policy.valueDiffFor(type, previousValue: 10, nextValue: 20),
          {'previousValue': 10, 'nextValue': 20},
        );
      }
      expect(
        policy.valueDiffFor(
          AuditEventType.other,
          previousValue: 10,
          nextValue: 20,
        ),
        isNull,
      );
    });

    test('retención: dentro, en el corte y expirado', () {
      final now = DateTime(2026, 12, 11, 8, 30);
      expect(policy.retentionCutoff(now), DateTime(2025, 12, 11, 8, 30));

      expect(
        policy.isWithinRetention(DateTime(2026, 1, 1), now),
        isTrue,
      );
      expect(
        policy.isWithinRetention(DateTime(2025, 12, 11, 8, 30), now),
        isTrue,
        reason: 'el evento exactamente en el corte aún se conserva',
      );
      expect(
        policy.isWithinRetention(DateTime(2025, 12, 11, 8, 29, 59), now),
        isFalse,
      );
      expect(policy.isExpired(DateTime(2025, 12, 10), now), isTrue);
      expect(policy.isExpired(DateTime(2026, 12, 11), now), isFalse);
    });
  });
}
