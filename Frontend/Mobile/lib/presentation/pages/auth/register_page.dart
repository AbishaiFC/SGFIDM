// Registro de Propietario — /auth/admin/register.
// Refs: PWA features/auth/pages/admin/register (Crea tu cuenta).

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/auth_validators.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_password_field.dart';

/// Página de registro del administrador principal del negocio.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.onRegister, this.onBackToLogin});

  /// Persiste la cuenta vía AuthRepository; si lanza, no hay navegación.
  final Future<void> Function(String name, String email, String password)?
      onRegister;
  final VoidCallback? onBackToLogin;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _loading = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _formError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    final String confirm = _confirmController.text;

    setState(() {
      _nameError = name.isEmpty ? 'Ingresa el nombre del administrador.' : null;
      _emailError = isValidAuthEmail(email) ? null : authEmailError;
      _passwordError =
          isStrongAuthPassword(password) ? null : authWeakPasswordError;
      _confirmError =
          password == confirm ? null : authPasswordMismatchError;
      _formError = null;
    });
    if (_nameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmError != null) {
      return;
    }

    setState(() => _loading = true);
    try {
      await widget.onRegister?.call(name, email, password);
    } catch (_) {
      if (mounted) {
        setState(
          () => _formError = 'No se pudo registrar. Inténtalo de nuevo.',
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
                'Crea tu cuenta',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: context.spacing.sm),
              const Text(
                'Registra la cuenta del administrador principal del negocio.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.spacing.xxl),
              SfTextField(
                controller: _nameController,
                label: 'Nombre del administrador',
                hintText: 'Ej. Ana Martínez',
                errorText: _nameError,
              ),
              SizedBox(height: context.spacing.lg),
              SfTextField(
                controller: _emailController,
                label: 'Correo electrónico',
                hintText: 'nombre@empresa.com',
                keyboardType: SfTextFieldKeyboardType.email,
                errorText: _emailError,
              ),
              SizedBox(height: context.spacing.lg),
              SfPasswordField(
                controller: _passwordController,
                label: 'Contraseña',
                errorText: _passwordError,
              ),
              SizedBox(height: context.spacing.lg),
              SfPasswordField(
                controller: _confirmController,
                label: 'Confirmar contraseña',
                errorText: _confirmError,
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
                child: const Text('Crear cuenta'),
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
