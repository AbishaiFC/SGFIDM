// Ticket FL-F4-01 — AUTH-01 Login del propietario.
// Refs: features/auth/pages/admin/login/login.component.ts; Docs/01-Specs/Specs_v2.3.md §2.1.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_password_field.dart';

/// Página de login del propietario (MVP Solo).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.onLogin, this.onRegister, this.onRecover});

  final Future<void> Function(String email, String password)? onLogin;
  final VoidCallback? onRegister;
  final VoidCallback? onRecover;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onLogin?.call(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } catch (_) {
      setState(() => _error = 'Credenciales inválidas');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.spacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'SGFIDM',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: context.spacing.xxl),
              SfTextField(
                controller: _emailController,
                label: 'Correo electrónico',
                keyboardType: SfTextFieldKeyboardType.email,
              ),
              SizedBox(height: context.spacing.lg),
              SfPasswordField(
                controller: _passwordController,
                label: 'Contraseña',
              ),
              if (_error != null) ...[
                SizedBox(height: context.spacing.sm),
                Text(_error!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
              ],
              SizedBox(height: context.spacing.xl),
              SfButton(
                fullWidth: true,
                loading: _loading,
                onPressed: _submit,
                child: const Text('Iniciar sesión'),
              ),
              SizedBox(height: context.spacing.lg),
              SfButton(
                variant: SfButtonVariant.tertiary,
                onPressed: widget.onRegister,
                child: const Text('Registrarse'),
              ),
              SfButton(
                variant: SfButtonVariant.tertiary,
                onPressed: widget.onRecover,
                child: const Text('Recuperar contraseña'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
