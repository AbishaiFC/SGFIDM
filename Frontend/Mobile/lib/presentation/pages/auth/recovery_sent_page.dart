// Confirmación de recuperación enviada — /auth/admin/recovery-sent.
// Refs: PWA features/auth/pages/admin/recovery-sent (Instrucciones enviadas).

import 'package:flutter/material.dart';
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
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Instrucciones enviadas',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Si el email está registrado, enviamos un enlace para '
                'restablecer la contraseña a:',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Correo ingresado',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                maskAuthEmail(email),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Si no lo encuentras, revisa la carpeta de correo no deseado.',
                textAlign: TextAlign.center,
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              if (_info != null) ...[
                const SizedBox(height: 8),
                Text(_info!, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 24),
              if (email.isNotEmpty)
                ElevatedButton(
                  onPressed: _sending ? null : _resend,
                  child: _sending
                      ? const CircularProgressIndicator()
                      : const Text('Enviar de nuevo'),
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
