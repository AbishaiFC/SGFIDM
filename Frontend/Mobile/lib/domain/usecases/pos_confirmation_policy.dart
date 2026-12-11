// Ticket FL-F5-10 — Auto-cierre de confirmación POS.

class PosConfirmationPolicy {
  const PosConfirmationPolicy({this.autoCloseSeconds = 3});

  static const String tapAction = 'tap';
  static const String printReceiptAction = 'print_receipt';

  final int autoCloseSeconds;

  /// Segundos para auto-cierre.
  int autoCloseDuration() => autoCloseSeconds;

  /// Verifica si debe auto-cerrar al cumplirse el plazo.
  bool shouldAutoClose(int secondsElapsed) =>
      secondsElapsed >= autoCloseSeconds;

  /// Acciones que omiten el auto-cierre y ejecutan su propia acción.
  List<String> skipActions() => [tapAction, printReceiptAction];

  /// True si [action] omite el auto-cierre (tap o imprimir comprobante).
  bool skipsAutoClose(String action) => skipActions().contains(action);
}
