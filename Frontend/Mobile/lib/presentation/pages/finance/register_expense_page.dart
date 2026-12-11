// Ticket FL-F4-13 — FIN-08 Registrar gasto.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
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
          padding: EdgeInsets.all(context.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SfTextField(
                controller: _conceptController,
                label: 'Concepto / Proveedor',
              ),
              SizedBox(height: context.spacing.lg),
              SfTextField(
                controller: _amountController,
                label: 'Monto',
                keyboardType: SfTextFieldKeyboardType.number,
              ),
              SizedBox(height: context.spacing.lg),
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
                SizedBox(height: context.spacing.lg),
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
                SizedBox(height: context.spacing.lg),
                Text(
                  widget.errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ],
              SizedBox(height: context.spacing.xl),
              SfButton(
                fullWidth: true,
                loading: _loading,
                onPressed: _submit,
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
