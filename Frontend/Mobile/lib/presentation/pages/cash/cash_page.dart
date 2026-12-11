// Ticket FL-F4-10 — CAJ-01 Caja / sesión activa.

import 'package:flutter/material.dart';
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
  });

  final bool isOpen;
  final String balance;
  final VoidCallback? onOpen;
  final VoidCallback? onClose;
  final VoidCallback? onMovement;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caja')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SfPanelCard(
                eyebrow: isOpen ? 'Caja abierta' : 'Caja cerrada',
                child: Text('Saldo: $balance'),
              ),
              const SizedBox(height: 16),
              if (!isOpen)
                ElevatedButton(
                  onPressed: onOpen,
                  child: const Text('Abrir caja'),
                )
              else ...[
                ElevatedButton(
                  onPressed: onMovement,
                  child: const Text('Registrar movimiento'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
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
