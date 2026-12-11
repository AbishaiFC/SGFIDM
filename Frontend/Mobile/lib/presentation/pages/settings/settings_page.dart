// Ticket FL-F4-15 — CONF-01 Configuración (hub).

import 'package:flutter/material.dart';

/// Página de configuración (hub) (MVP Solo).
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    this.items = const [],
    this.onItemTap,
  });

  final List<SettingsItem> items;
  final ValueChanged<int>? onItemTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: SafeArea(
        child: ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return ListTile(
              leading: Icon(item.icon),
              title: Text(item.title),
              subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
              onTap: onItemTap != null ? () => onItemTap!(index) : null,
            );
          },
        ),
      ),
    );
  }
}

class SettingsItem {
  const SettingsItem({
    required this.title,
    required this.icon,
    this.subtitle,
  });

  final String title;
  final IconData icon;
  final String? subtitle;
}
