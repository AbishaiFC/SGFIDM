// Ticket FL-F4-02 — INICIO-01 Bienvenida y configuración.

import 'package:flutter/material.dart';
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

  @override
  void dispose() {
    _nameController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await widget.onSave?.call(
        _nameController.text.trim(),
        _currencyController.text.trim(),
      );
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
                'Bienvenido a SGFIDM',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Configura tu negocio para comenzar',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SfTextField(
                controller: _nameController,
                label: 'Nombre del negocio',
              ),
              const SizedBox(height: 16),
              SfTextField(
                controller: _currencyController,
                label: 'Moneda',
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Guardar y continuar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
