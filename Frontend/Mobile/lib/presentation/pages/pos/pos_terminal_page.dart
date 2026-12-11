// Ticket FL-F4-09 — POS-01 Terminal de venta.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Página de terminal de venta POS (MVP Solo).
class PosTerminalPage extends StatefulWidget {
  const PosTerminalPage({
    super.key,
    this.cartItems = const [],
    this.total = '0.00',
    this.onAddProduct,
    this.onCheckout,
    this.onScan,
    this.errorMessage,
  });

  final List<PosCartItem> cartItems;
  final String total;
  final VoidCallback? onAddProduct;
  final VoidCallback? onCheckout;
  final VoidCallback? onScan;
  final String? errorMessage;

  @override
  State<PosTerminalPage> createState() => _PosTerminalPageState();
}

class PosCartItem {
  const PosCartItem({required this.name, required this.price, this.quantity = 1});

  final String name;
  final String price;
  final int quantity;
}

class _PosTerminalPageState extends State<PosTerminalPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('POS')),
      body: SafeArea(
        child: Column(
          children: [
            // Cart
            Expanded(
              child: widget.cartItems.isEmpty
                  ? const Center(child: Text('Carrito vacío'))
                  : ListView.builder(
                      itemCount: widget.cartItems.length,
                      itemBuilder: (context, index) {
                        final item = widget.cartItems[index];
                        return ListTile(
                          title: Text(item.name),
                          subtitle: Text('x${item.quantity}'),
                          trailing: Text(item.price),
                        );
                      },
                    ),
            ),
            // Total & actions
            Padding(
              padding: EdgeInsets.all(context.spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Total: ${widget.total}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                  if (widget.errorMessage != null) ...[
                    SizedBox(height: context.spacing.sm),
                    Text(
                      widget.errorMessage!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  SizedBox(height: context.spacing.sm),
                  OutlinedButton.icon(
                    onPressed: widget.onAddProduct,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Agregar producto'),
                  ),
                  SizedBox(height: context.spacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: widget.onScan,
                          icon: const Icon(Icons.qr_code_scanner),
                          label: const Text('Escanear'),
                        ),
                      ),
                      SizedBox(width: context.spacing.sm),
                      Expanded(
                        child: SfButton(
                          onPressed: widget.onCheckout,
                          child: const Text('Cobrar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
