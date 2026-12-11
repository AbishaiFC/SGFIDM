// Ticket FL-F4-11 — CAJ-02 Abrir caja.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Página de apertura de caja (MVP Solo).
class OpenCashPage extends StatefulWidget {
  const OpenCashPage({
    super.key,
    this.suggestedAmount = '0',
    this.onOpen,
    this.errorMessage,
  });

  final String suggestedAmount;
  final Future<void> Function(String amount)? onOpen;
  final String? errorMessage;

  @override
  State<OpenCashPage> createState() => _OpenCashPageState();
}

class _OpenCashPageState extends State<OpenCashPage> {
  late final TextEditingController _amountController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.suggestedAmount);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await widget.onOpen?.call(_amountController.text.trim());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Abrir caja')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SfTextField(
                controller: _amountController,
                label: 'Fondo inicial',
                keyboardType: SfTextFieldKeyboardType.number,
              ),
              if (widget.errorMessage != null) ...[
                const SizedBox(height: 12),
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
                    : const Text('Abrir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
