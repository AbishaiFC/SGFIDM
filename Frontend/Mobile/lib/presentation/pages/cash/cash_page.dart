// Ticket FL-F4-10 — CAJ-01 Caja / sesión activa.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_panel_card.dart';

/// Página de caja / sesión activa (MVP Solo).
class CashPage extends StatelessWidget {
  const CashPage({
    super.key,
    this.isOpen = false,
    this.balance = '0.00',
    this.onOpen,
    this.onClose,
    this.onMovement,
    this.errorMessage,
    this.warningMessage,
    this.movementLines = const <String>[],
  });

  final bool isOpen;
  final String balance;
  final VoidCallback? onOpen;
  final VoidCallback? onClose;
  final VoidCallback? onMovement;
  final String? errorMessage;

  /// Aviso de caja huérfana (FL-F5-04); no bloquea la operación.
  final String? warningMessage;
  final List<String> movementLines;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caja')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SfPanelCard(
                eyebrow: isOpen ? 'Caja abierta' : 'Caja cerrada',
                child: Text('Saldo: $balance'),
              ),
              if (warningMessage != null) ...[
                SizedBox(height: context.spacing.md),
                Text(
                  warningMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.semanticColors.warning),
                ),
              ],
              if (errorMessage != null) ...[
                SizedBox(height: context.spacing.lg),
                Text(
                  errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ],
              SizedBox(height: context.spacing.lg),
              if (movementLines.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: movementLines.length,
                    itemBuilder: (context, index) => ListTile(
                      dense: true,
                      title: Text(movementLines[index]),
                    ),
                  ),
                )
              else
                const Spacer(),
              SizedBox(height: context.spacing.lg),
              if (!isOpen)
                SfButton(
                  fullWidth: true,
                  onPressed: onOpen,
                  child: const Text('Abrir caja'),
                )
              else ...[
                SfButton(
                  fullWidth: true,
                  onPressed: onMovement,
                  child: const Text('Registrar movimiento'),
                ),
                SizedBox(height: context.spacing.sm),
                SfButton(
                  fullWidth: true,
                  variant: SfButtonVariant.secondary,
                  onPressed: onClose,
                  child: const Text('Cerrar caja'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
