// Verificación de correo — /auth/admin/verify-email.
// Refs: PWA features/auth/pages/admin/verify-email (Confirma tu email).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Espera de reenvío, igual que el recordatorio del PWA (60 s).
const int verifyEmailResendCooldownSeconds = 60;

/// Página de verificación de correo tras el registro o por enlace (token).
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({
    super.key,
    this.email = '',
    this.token,
    this.onVerifyToken,
    this.onResend,
    this.onBackToLogin,
  });

  /// Correo destino del enlace de verificación.
  final String email;

  /// Token del enlace de verificación; si viene, se confirma al abrir.
  final String? token;

  /// Procesa [token] vía AuthRepository.verifyEmail.
  final Future<void> Function(String token)? onVerifyToken;

  /// Reenvía el correo vía AuthRepository.resendVerification.
  final Future<void> Function(String email)? onResend;
  final VoidCallback? onBackToLogin;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  late final TextEditingController _emailController =
      TextEditingController(text: widget.email);

  Timer? _cooldownTimer;
  int _cooldown = verifyEmailResendCooldownSeconds;
  bool _resending = false;
  String? _info;
  String? _error;

  bool _verifying = false;
  bool _verified = false;
  bool _verifyFailed = false;

  @override
  void initState() {
    super.initState();
    _startCooldown();
    final String? token = widget.token;
    if (token != null && token.isNotEmpty) {
      _verify(token);
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldown = verifyEmailResendCooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_cooldown > 0) _cooldown--;
        if (_cooldown == 0) timer.cancel();
      });
    });
  }

  Future<void> _verify(String token) async {
    setState(() {
      _verifying = true;
      _verifyFailed = false;
    });
    try {
      await widget.onVerifyToken?.call(token);
      if (mounted) {
        setState(() {
          _verified = true;
          _verifying = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _verifyFailed = true;
          _verifying = false;
        });
      }
    }
  }

  Future<void> _resend() async {
    final String email = widget.email.trim();
    if (email.isEmpty || _resending || _cooldown > 0) return;
    setState(() {
      _resending = true;
      _error = null;
      _info = null;
    });
    try {
      await widget.onResend?.call(email);
      if (mounted) {
        setState(() => _info = 'Te enviamos un nuevo enlace de verificación.');
        _startCooldown();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo reenviar el correo.');
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Widget _resendButton() {
    return SfButton(
      fullWidth: true,
      loading: _resending,
      enabled: widget.email.trim().isNotEmpty && _cooldown == 0,
      onPressed: _resend,
      child: const Text('Reenviar correo'),
    );
  }

  Widget _cooldownHint() {
    return Text(
      _cooldown > 0
          ? 'Podrás solicitar otro enlace en $_cooldown segundos.'
          : 'Si no recibiste el correo, solicita otro enlace.',
      textAlign: TextAlign.center,
    );
  }

  Widget _loginButton(String label) => SfButton(
        variant: SfButtonVariant.tertiary,
        onPressed: widget.onBackToLogin,
        child: Text(label),
      );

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
              if (_verifying) ...[
                const CircularProgressIndicator(),
                SizedBox(height: context.spacing.lg),
                const Text(
                  'Verificando tu correo…',
                  textAlign: TextAlign.center,
                ),
              ] else if (_verified) ...[
                const Icon(Icons.verified, size: 56),
                SizedBox(height: context.spacing.lg),
                Text(
                  'Correo verificado',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: context.spacing.sm),
                const Text(
                  'Tu correo quedó confirmado. Ya puedes iniciar sesión.',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: context.spacing.xl),
                SfButton(
                  fullWidth: true,
                  onPressed: widget.onBackToLogin,
                  child: const Text('Ir a iniciar sesión'),
                ),
              ] else ...[
                Text(
                  _verifyFailed
                      ? 'Enlace inválido o expirado'
                      : 'Confirma tu correo electrónico',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: context.spacing.sm),
                Text(
                  _verifyFailed
                      ? 'El enlace de verificación no es válido o ya expiró. '
                          'Solicita uno nuevo para continuar.'
                      : 'Enviamos un enlace de verificación a la siguiente '
                          'dirección:',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: context.spacing.lg),
                if (widget.email.isNotEmpty)
                  SfTextField(
                    controller: _emailController,
                    label: 'Correo electrónico',
                    readOnly: true,
                  ),
                if (_error != null) ...[
                  SizedBox(height: context.spacing.sm),
                  Text(_error!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
                ],
                if (_info != null) ...[
                  SizedBox(height: context.spacing.sm),
                  Text(_info!, textAlign: TextAlign.center),
                ],
                SizedBox(height: context.spacing.xl),
                _resendButton(),
                SizedBox(height: context.spacing.sm),
                _cooldownHint(),
                SizedBox(height: context.spacing.lg),
                _loginButton(
                  _verifyFailed
                      ? 'Volver al inicio de sesión'
                      : '¿Ya verificaste tu correo? Iniciar sesión',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
