// Ticket FL-F4-02 — INICIO-01 Bienvenida y configuración.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Página de bienvenida y configuración inicial del negocio (MVP Solo).
class WelcomeConfigPage extends StatefulWidget {
  const WelcomeConfigPage({super.key, this.onSave});

  final Future<void> Function(String name, String currency)? onSave;

  @override
  State<WelcomeConfigPage> createState() => _WelcomeConfigPageState();
}

class _WelcomeConfigPageState extends State<WelcomeConfigPage> {
  final _nameController = TextEditingController();
  final _currencyController = TextEditingController(text: 'MXN');
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onSave?.call(
        _nameController.text.trim(),
        _currencyController.text.trim(),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo guardar la configuración. Inténtalo de nuevo.',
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
        child: Padding(
          padding: EdgeInsets.all(context.spacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Bienvenido a SGFIDM',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: context.spacing.sm),
              const Text(
                'Configura tu negocio para comenzar',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: context.spacing.xxl),
              SfTextField(
                controller: _nameController,
                label: 'Nombre del negocio',
              ),
              SizedBox(height: context.spacing.lg),
              SfTextField(
                controller: _currencyController,
                label: 'Moneda',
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
                child: const Text('Guardar y continuar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
