// Ticket FL-F4-07 — PROD-02 Registrar producto.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Página de registro de producto (MVP Solo).
class RegisterProductPage extends StatefulWidget {
  const RegisterProductPage({super.key, this.onSave});

  final Future<void> Function(String name, String price)? onSave;

  @override
  State<RegisterProductPage> createState() => _RegisterProductPageState();
}

class _RegisterProductPageState extends State<RegisterProductPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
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
        _priceController.text.trim(),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo guardar el producto. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar producto')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SfTextField(
                controller: _nameController,
                label: 'Nombre del producto',
              ),
              SizedBox(height: context.spacing.lg),
              SfTextField(
                controller: _priceController,
                label: 'Precio',
                keyboardType: SfTextFieldKeyboardType.number,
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
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
