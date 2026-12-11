// Validaciones compartidas de los flujos de autenticación (registro,
// recuperación y restablecimiento). La fortaleza de contraseña replica la
// regla del PWA: mínimo 8 caracteres, 1 mayúscula y 1 número.

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final RegExp _uppercasePattern = RegExp(r'[A-Z]');
final RegExp _digitPattern = RegExp(r'\d');

/// True si [value] tiene formato de correo electrónico válido.
bool isValidAuthEmail(String value) =>
    _emailPattern.hasMatch(value.trim());

/// True si [value] cumple la fortaleza mínima exigida.
bool isStrongAuthPassword(String value) =>
    value.length >= 8 &&
    _uppercasePattern.hasMatch(value) &&
    _digitPattern.hasMatch(value);

/// Enmascara el correo como en el PWA: primera letra del usuario + •••••@dominio.
String maskAuthEmail(String email) {
  final String trimmed = email.trim();
  if (trimmed.isEmpty) return 'e•••••@empresa.com';
  final List<String> parts = trimmed.split('@');
  if (parts.length != 2 || parts[1].isEmpty) return trimmed;
  final String first = parts[0].isEmpty ? 'a' : parts[0][0];
  return '$first•••••@${parts[1]}';
}

const String authEmailError = 'Ingresa un correo electrónico válido.';
const String authPasswordMismatchError = 'Las contraseñas no coinciden.';
const String authWeakPasswordError =
    'La contraseña debe incluir al menos 8 caracteres, una letra mayúscula y un número.';
