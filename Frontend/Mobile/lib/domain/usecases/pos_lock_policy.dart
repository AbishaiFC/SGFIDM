// Ticket FL-F5-05 — PIN y bloqueo de terminal.

class PosLockPolicy {
  const PosLockPolicy({this.timeoutMinutes = 15, this.maxAttempts = 5});

  final int timeoutMinutes;
  final int maxAttempts;

  /// Valida que el PIN tenga 6 dígitos.
  bool isValidPin(String pin) => RegExp(r'^\d{6}$').hasMatch(pin);

  /// Verifica si se debe bloquear por inactividad.
  bool shouldLock(int minutesInactive) => minutesInactive >= timeoutMinutes;

  /// Igual que [shouldLock] recibiendo la inactividad como [Duration]
  /// medida desde la actividad real del ciclo de vida (pausa/reanudación
  /// de la app), no desde la última petición al servidor.
  bool shouldLockFor(Duration inactive) =>
      inactive.inMinutes >= timeoutMinutes;

  /// Verifica si se excedieron los intentos.
  bool isLockedOut(int attempts) => attempts >= maxAttempts;

  /// El PIN no inicia sesión (solo desbloquea).
  bool pinStartsSession() => false;
}
