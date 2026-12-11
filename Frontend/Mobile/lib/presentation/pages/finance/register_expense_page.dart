// Ticket FL-F4-13 — FIN-08 Registrar gasto.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Página de registro de gasto (MVP Solo).
class RegisterExpensePage extends StatefulWidget {
  const RegisterExpensePage({super.key, this.onSave});

  final Future<void> Function(String concept, String amount, String category)? onSave;

  @override
  State<RegisterExpensePage> createState() => _RegisterExpensePageState();
}

class _RegisterExpensePageState extends State<RegisterExpensePage> {
  final _conceptController = TextEditingController();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _conceptController.dispose();
    _amountController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await widget.onSave?.call(
        _conceptController.text.trim(),
        _amountController.text.trim(),
        _categoryController.text.trim(),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar gasto')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SfTextField(
                controller: _conceptController,
                label: 'Concepto / Proveedor',
              ),
              const SizedBox(height: 16),
              SfTextField(
                controller: _amountController,
                label: 'Monto',
                keyboardType: SfTextFieldKeyboardType.number,
              ),
              const SizedBox(height: 16),
              SfTextField(
                controller: _categoryController,
                label: 'Categoría',
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
