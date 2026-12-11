// Recuperación de cuenta — /auth/admin/recover-account.
// Refs: PWA features/auth/pages/admin/recover-account (Recupera tu cuenta).

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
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
          padding: EdgeInsets.all(context.spacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Recupera tu cuenta',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: context.spacing.sm),
              const Text(
                'Escribe el correo con el que te registraste. Te enviaremos '
                'instrucciones para restablecer tu contraseña.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.spacing.xxl),
              SfTextField(
                controller: _emailController,
                label: 'Correo electrónico',
                hintText: 'nombre@empresa.com',
                keyboardType: SfTextFieldKeyboardType.email,
                errorText: _emailError,
              ),
              if (_formError != null) ...[
                SizedBox(height: context.spacing.sm),
                Text(_formError!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
              ],
              SizedBox(height: context.spacing.xl),
              SfButton(
                fullWidth: true,
                loading: _loading,
                onPressed: _submit,
                child: const Text('Enviar instrucciones'),
              ),
              SizedBox(height: context.spacing.lg),
              SfButton(
                variant: SfButtonVariant.tertiary,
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
