// Confirmación de recuperación enviada — /auth/admin/recovery-sent.
// Refs: PWA features/auth/pages/admin/recovery-sent (Instrucciones enviadas).

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/auth_validators.dart';

/// Página de confirmación tras solicitar la recuperación de cuenta.
class RecoverySentPage extends StatefulWidget {
  const RecoverySentPage({
    super.key,
    this.email = '',
    this.onResend,
    this.onBackToLogin,
  });

  /// Correo al que se enviaron las instrucciones (contexto de la ruta).
  final String email;

  /// Reenvía la solicitud vía AuthRepository.recoveryAccount.
  final Future<void> Function(String email)? onResend;
  final VoidCallback? onBackToLogin;

  @override
  State<RecoverySentPage> createState() => _RecoverySentPageState();
}

class _RecoverySentPageState extends State<RecoverySentPage> {
  bool _sending = false;
  String? _info;
  String? _error;

  Future<void> _resend() async {
    final String email = widget.email.trim();
    if (email.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
      _info = null;
    });
    try {
      await widget.onResend?.call(email);
      if (mounted) {
        setState(() => _info = 'Te enviamos un nuevo enlace de recuperación.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo reenviar el correo.');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String email = widget.email.trim();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.spacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Instrucciones enviadas',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: context.spacing.sm),
              const Text(
                'Si el email está registrado, enviamos un enlace para '
                'restablecer la contraseña a:',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.spacing.lg),
              const Text(
                'Correo ingresado',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: context.spacing.xs),
              Text(
                maskAuthEmail(email),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.spacing.sm),
              const Text(
                'Si no lo encuentras, revisa la carpeta de correo no deseado.',
                textAlign: TextAlign.center,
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
              if (email.isNotEmpty)
                SfButton(
                  fullWidth: true,
                  loading: _sending,
                  onPressed: _resend,
                  child: const Text('Enviar de nuevo'),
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
