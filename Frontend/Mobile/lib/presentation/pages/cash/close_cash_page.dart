// Ticket FL-F4-12 — CAJ-03/05 Cerrar caja y resumen.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

/// Página de cierre de caja (MVP Solo).
class CloseCashPage extends StatefulWidget {
  const CloseCashPage({
    super.key,
    this.expectedAmount = '0.00',
    this.onClose,
    this.errorMessage,
    this.summaryExpected,
    this.summaryCounted,
    this.summaryDifference,
    this.summaryReason,
    this.onDone,
  });

  final String expectedAmount;
  final Future<void> Function(String counted, String reason)? onClose;
  final String? errorMessage;

  /// Resumen inmutable del cierre ya realizado; si se informan estos
  /// campos la página muestra el resumen en lugar del formulario.
  final String? summaryExpected;
  final String? summaryCounted;
  final String? summaryDifference;
  final String? summaryReason;
  final VoidCallback? onDone;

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
    if (widget.summaryExpected != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resumen de cierre')),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(context.spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Monto esperado: ${widget.summaryExpected}'),
                SizedBox(height: context.spacing.sm),
                Text('Monto contado: ${widget.summaryCounted ?? ''}'),
                SizedBox(height: context.spacing.sm),
                Text('Diferencia: ${widget.summaryDifference ?? ''}'),
                if (widget.summaryReason != null &&
                    widget.summaryReason!.isNotEmpty) ...[
                  SizedBox(height: context.spacing.sm),
                  Text('Motivo: ${widget.summaryReason}'),
                ],
                SizedBox(height: context.spacing.xl),
                SfButton(
                  fullWidth: true,
                  onPressed: widget.onDone,
                  child: const Text('Volver a caja'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Cerrar caja')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Monto esperado: ${widget.expectedAmount}'),
              if (widget.errorMessage != null) ...[
                SizedBox(height: context.spacing.md),
                Text(
                  widget.errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ],
              SizedBox(height: context.spacing.lg),
              SfTextField(
                controller: _countedController,
                label: 'Monto contado',
                keyboardType: SfTextFieldKeyboardType.number,
              ),
              SizedBox(height: context.spacing.lg),
              SfTextField(
                controller: _reasonController,
                label: 'Motivo de diferencia (si aplica)',
              ),
              SizedBox(height: context.spacing.xl),
              SfButton(
                fullWidth: true,
                loading: _loading,
                onPressed: _submit,
                child: const Text('Cerrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
