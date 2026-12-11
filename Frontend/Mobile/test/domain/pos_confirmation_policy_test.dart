// Ticket FL-F5-10 — Auto-cierre de confirmación POS.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/usecases/pos_confirmation_policy.dart';

void main() {
  const policy = PosConfirmationPolicy();

  group('PosConfirmationPolicy', () {
    test('auto-cierre a los 3s', () {
      expect(policy.autoCloseDuration(), 3);
    });

    test('debe auto-cerrar a los 3s', () {
      expect(policy.shouldAutoClose(0), isFalse);
      expect(policy.shouldAutoClose(2), isFalse);
      expect(policy.shouldAutoClose(3), isTrue);
      expect(policy.shouldAutoClose(4), isTrue);
      expect(policy.shouldAutoClose(30), isTrue);
    });

    test('acciones que omiten auto-cierre', () {
      expect(policy.skipActions(), contains('tap'));
      expect(policy.skipActions(), contains('print_receipt'));
      expect(policy.skipsAutoClose(PosConfirmationPolicy.tapAction), isTrue);
      expect(
        policy.skipsAutoClose(PosConfirmationPolicy.printReceiptAction),
        isTrue,
      );
      expect(policy.skipsAutoClose('timeout'), isFalse);
      expect(policy.skipsAutoClose('checkout'), isFalse);
    });

    test('configuración personalizada', () {
      const custom = PosConfirmationPolicy(autoCloseSeconds: 5);
      expect(custom.shouldAutoClose(5), isTrue);
      expect(custom.shouldAutoClose(4), isFalse);
    });
  });
}
