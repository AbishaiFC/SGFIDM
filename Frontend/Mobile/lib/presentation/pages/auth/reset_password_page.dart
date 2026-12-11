// Restablecimiento de contraseña — /auth/admin/reset-password.
// Refs: PWA features/auth/pages/admin/reset-password (Crea una nueva contraseña).

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/auth_validators.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_password_field.dart';

/// Página para definir una nueva contraseña con el token de recuperación.
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({
    super.key,
    this.token,
    this.onReset,
    this.onBackToLogin,
    this.onRequestNewLink,
  });

  /// Token de recuperación del enlace; null/vacío = enlace inválido.
  final String? token;

  /// Restablece vía AuthRepository.resetPassword; si lanza, no hay éxito.
  final Future<void> Function(String token, String newPassword)? onReset;
  final VoidCallback? onBackToLogin;

  /// Navega a solicitar un nuevo enlace de recuperación.
  final VoidCallback? onRequestNewLink;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _loading = false;
  bool _success = false;
  String? _passwordError;
  String? _confirmError;
  String? _formError;

  bool get _invalidLink => (widget.token ?? '').trim().isEmpty;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String password = _passwordController.text;
    final String confirm = _confirmController.text;

    setState(() {
      _passwordError =
          isStrongAuthPassword(password) ? null : authWeakPasswordError;
      _confirmError =
          password == confirm ? null : authPasswordMismatchError;
      _formError = null;
    });
    if (_passwordError != null || _confirmError != null) return;

    setState(() => _loading = true);
    try {
      await widget.onReset?.call(widget.token!.trim(), password);
      if (mounted) setState(() => _success = true);
    } catch (_) {
      if (mounted) {
        setState(
          () => _formError =
              'No se pudo actualizar la contraseña. Solicita un nuevo enlace.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_invalidLink) ...[
                const Text(
                  'Enlace inválido',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'No se pudo abrir el enlace. Solicita uno nuevo para continuar.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'El enlace es incorrecto o ya se usó. Solicita uno nuevo.',
                  style: TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: widget.onRequestNewLink,
                  child: const Text('Solicitar un nuevo enlace'),
                ),
              ] else if (_success) ...[
                const Icon(Icons.verified, size: 56),
                const SizedBox(height: 16),
                const Text(
                  'Contraseña actualizada',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tu contraseña se actualizó correctamente.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: widget.onBackToLogin,
                  child: const Text('Ir a iniciar sesión'),
                ),
              ] else ...[
                const Text(
                  'Crea una nueva contraseña',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Define la nueva contraseña de tu cuenta',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                SfPasswordField(
                  controller: _passwordController,
                  label: 'Nueva contraseña',
                  errorText: _passwordError,
                ),
                const SizedBox(height: 16),
                SfPasswordField(
                  controller: _confirmController,
                  label: 'Confirmar contraseña',
                  errorText: _confirmError,
                ),
                if (_formError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _formError!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const CircularProgressIndicator()
                      : const Text('Guardar nueva contraseña'),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: widget.onBackToLogin,
                  child: const Text('Volver al inicio de sesión'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
