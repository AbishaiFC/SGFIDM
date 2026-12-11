// Ticket FL-F4-06 — PROD-01 Catálogo de productos.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_search_bar.dart';

/// Página de catálogo de productos (MVP Solo).
class ProductsPage extends StatefulWidget {
  const ProductsPage({
    super.key,
    this.products = const [],
    this.onSearch,
    this.onProductTap,
  });

  final List<ProductItem> products;
  final ValueChanged<String>? onSearch;
  final ValueChanged<int>? onProductTap;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class ProductItem {
  const ProductItem({required this.name, required this.price, this.code});

  final String name;
  final String price;
  final String? code;
}

class _ProductsPageState extends State<ProductsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(context.spacing.sm),
              child:               SfSearchBar(
                hintText: 'Buscar producto…',
                onChanged: widget.onSearch,
              ),
            ),
            Expanded(
              child: widget.products.isEmpty
                  ? const Center(child: Text('Sin productos'))
                  : ListView.builder(
                      itemCount: widget.products.length,
                      itemBuilder: (context, index) {
                        final p = widget.products[index];
                        return ListTile(
                          title: Text(p.name),
                          subtitle: p.code != null ? Text(p.code!) : null,
                          trailing: Text(p.price),
                          onTap: widget.onProductTap != null
                              ? () => widget.onProductTap!(index)
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
