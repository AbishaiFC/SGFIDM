// Ticket FL-F4-01 — AUTH-01 Login del propietario.
// Refs: features/auth/pages/admin/login/login.component.ts; Docs/01-Specs/Specs_v2.3.md §2.1.

import 'package:flutter/material.dart';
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
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'SGFIDM',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              SfTextField(
                controller: _emailController,
                label: 'Correo electrónico',
                keyboardType: SfTextFieldKeyboardType.email,
              ),
              const SizedBox(height: 16),
              SfPasswordField(
                controller: _passwordController,
                label: 'Contraseña',
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Iniciar sesión'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: widget.onRegister,
                child: const Text('Registrarse'),
              ),
              TextButton(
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
