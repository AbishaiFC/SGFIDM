// Ticket FL-F4-13 — FIN-08 Registrar gasto.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Página de registro de gasto (MVP Solo).
class RegisterExpensePage extends StatefulWidget {
  const RegisterExpensePage({
    super.key,
    this.onSave,
    this.categories = const <String>[],
    this.paymentMethods = const <String>[],
    this.errorMessage,
  });

  final Future<void> Function(
    String concept,
    String amount,
    String category,
    String paymentMethod,
  )? onSave;

  /// Nombres de categorías de gasto; si está vacía se acepta texto libre.
  final List<String> categories;

  /// Nombres de métodos de pago disponibles.
  final List<String> paymentMethods;

  final String? errorMessage;

  @override
  State<RegisterExpensePage> createState() => _RegisterExpensePageState();
}

class _RegisterExpensePageState extends State<RegisterExpensePage> {
  final _conceptController = TextEditingController();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  bool _loading = false;
  String? _category;
  String? _method;

  @override
  void initState() {
    super.initState();
    if (widget.categories.isNotEmpty) _category = widget.categories.first;
    if (widget.paymentMethods.isNotEmpty) {
      _method = widget.paymentMethods.first;
    }
  }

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
        _category ?? _categoryController.text.trim(),
        _method ?? '',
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
              if (widget.categories.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items: widget.categories
                      .map(
                        (name) => DropdownMenuItem<String>(
                          value: name,
                          child: Text(name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => _category = value,
                )
              else
                SfTextField(
                  controller: _categoryController,
                  label: 'Categoría',
                ),
              if (widget.paymentMethods.isNotEmpty) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _method,
                  decoration:
                      const InputDecoration(labelText: 'Método de pago'),
                  items: widget.paymentMethods
                      .map(
                        (name) => DropdownMenuItem<String>(
                          value: name,
                          child: Text(name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => _method = value,
                ),
              ],
              if (widget.errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  widget.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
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
