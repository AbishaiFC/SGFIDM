// Ticket FL-F4-05 — INICIO-06 Actividad reciente.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_empty_state.dart';

/// Panel de actividad reciente como pantalla completa (MVP Solo).
class ActivityPanel extends StatelessWidget {
  const ActivityPanel({
    super.key,
    this.activities = const [],
    this.onCta,
  });

  final List<String> activities;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Actividad reciente')),
        body: SfEmptyState(
          title: 'Sin actividad',
          message: 'No hay actividad reciente',
          actionLabel: 'Ir al dashboard',
          onAction: onCta,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Actividad reciente')),
      body: SafeArea(
        child: ListView.builder(
          itemCount: activities.length,
          itemBuilder: (context, index) {
            return ListTile(title: Text(activities[index]));
          },
        ),
      ),
    );
  }
}
