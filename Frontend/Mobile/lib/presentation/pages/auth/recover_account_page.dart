// Recuperación de cuenta — /auth/admin/recover-account.
// Refs: PWA features/auth/pages/admin/recover-account (Recupera tu cuenta).

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/auth_validators.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Página para solicitar instrucciones de restablecimiento de contraseña.
class RecoverAccountPage extends StatefulWidget {
  const RecoverAccountPage({super.key, this.onRecover, this.onBackToLogin});

  /// Envía la solicitud vía AuthRepository.recoveryAccount.
  final Future<void> Function(String email)? onRecover;
  final VoidCallback? onBackToLogin;

  @override
  State<RecoverAccountPage> createState() => _RecoverAccountPageState();
}

class _RecoverAccountPageState extends State<RecoverAccountPage> {
  final _emailController = TextEditingController();
  bool _loading = false;
  String? _emailError;
  String? _formError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String email = _emailController.text.trim();
    setState(() {
      _emailError = isValidAuthEmail(email) ? null : authEmailError;
      _formError = null;
    });
    if (_emailError != null) return;

    setState(() => _loading = true);
    try {
      await widget.onRecover?.call(email);
    } catch (_) {
      if (mounted) {
        setState(
          () => _formError = 'No se pudo enviar el correo. Inténtalo de nuevo.',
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
              const Text(
                'Recupera tu cuenta',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Escribe el correo con el que te registraste. Te enviaremos '
                'instrucciones para restablecer tu contraseña.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SfTextField(
                controller: _emailController,
                label: 'Correo electrónico',
                hintText: 'nombre@empresa.com',
                keyboardType: SfTextFieldKeyboardType.email,
                errorText: _emailError,
              ),
              if (_formError != null) ...[
                const SizedBox(height: 8),
                Text(_formError!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Enviar instrucciones'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: widget.onBackToLogin,
                child: const Text('Volver al inicio de sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
