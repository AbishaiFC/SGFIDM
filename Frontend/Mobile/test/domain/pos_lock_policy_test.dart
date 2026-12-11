// Ticket FL-F5-05 — PIN y bloqueo de terminal.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/usecases/pos_lock_policy.dart';

void main() {
  const policy = PosLockPolicy();

  group('PosLockPolicy', () {
    test('PIN válido de 6 dígitos', () {
      expect(policy.isValidPin('123456'), isTrue);
    });

    test('PIN inválido', () {
      expect(policy.isValidPin('12345'), isFalse);
      expect(policy.isValidPin('abcdef'), isFalse);
      expect(policy.isValidPin('1234567'), isFalse);
    });

    test('bloqueo por inactividad 15 min', () {
      expect(policy.shouldLock(15), isTrue);
      expect(policy.shouldLock(14), isFalse);
    });

    test('bloqueo por duración en el umbral exacto', () {
      expect(
        policy.shouldLockFor(const Duration(minutes: 14, seconds: 59)),
        isFalse,
      );
      expect(policy.shouldLockFor(const Duration(minutes: 15)), isTrue);
      expect(policy.shouldLockFor(const Duration(minutes: 16)), isTrue);
      expect(policy.shouldLockFor(const Duration(minutes: -1)), isFalse);
    });

    test('lockout tras 5 intentos', () {
      expect(policy.isLockedOut(5), isTrue);
      expect(policy.isLockedOut(4), isFalse);
    });

    test('PIN no inicia sesión', () {
      expect(policy.pinStartsSession(), isFalse);
    });

    test('configuración personalizada', () {
      const custom = PosLockPolicy(timeoutMinutes: 10, maxAttempts: 3);
      expect(custom.shouldLock(10), isTrue);
      expect(custom.isLockedOut(3), isTrue);
    });
  });
}
