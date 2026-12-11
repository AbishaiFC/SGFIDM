// Ticket FL-F4-08 — INV-01 Existencias generales.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Página de existencias generales (MVP Solo).
class InventoryPage extends StatelessWidget {
  const InventoryPage({
    super.key,
    this.items = const [],
  });

  final List<InventoryItem> items;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Existencias')),
      body: SafeArea(
        child: items.isEmpty
            ? const Center(child: Text('Sin existencias'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    title: Text(item.productName),
                    subtitle: Text('Stock: ${item.stock}'),
                    trailing: item.lowStock
                        ? Icon(Icons.warning, color: context.semanticColors.warning)
                        : null,
                  );
                },
              ),
      ),
    );
  }
}

class InventoryItem {
  const InventoryItem({
    required this.productName,
    required this.stock,
    this.lowStock = false,
  });

  final String productName;
  final int stock;
  final bool lowStock;
}
