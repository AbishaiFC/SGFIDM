// Ticket FL-F4-12 — CAJ-03/05 Cerrar caja y resumen.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Página de cierre de caja (MVP Solo).
class CloseCashPage extends StatefulWidget {
  const CloseCashPage({
    super.key,
    this.expectedAmount = '0.00',
    this.onClose,
  });

  final String expectedAmount;
  final Future<void> Function(String counted, String reason)? onClose;

  @override
  State<CloseCashPage> createState() => _CloseCashPageState();
}

class _CloseCashPageState extends State<CloseCashPage> {
  final _countedController = TextEditingController();
  final _reasonController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _countedController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await widget.onClose?.call(
        _countedController.text.trim(),
        _reasonController.text.trim(),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cerrar caja')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Monto esperado: ${widget.expectedAmount}'),
              const SizedBox(height: 16),
              SfTextField(
                controller: _countedController,
                label: 'Monto contado',
                keyboardType: SfTextFieldKeyboardType.number,
              ),
              const SizedBox(height: 16),
              SfTextField(
                controller: _reasonController,
                label: 'Motivo de diferencia (si aplica)',
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Cerrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
