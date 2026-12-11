// Ticket FL-F4-09 — POS-01 Terminal de venta.

import 'package:flutter/material.dart';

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
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Total: ${widget.total}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  if (widget.errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      widget.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: widget.onAddProduct,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Agregar producto'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: widget.onScan,
                          icon: const Icon(Icons.qr_code_scanner),
                          label: const Text('Escanear'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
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
