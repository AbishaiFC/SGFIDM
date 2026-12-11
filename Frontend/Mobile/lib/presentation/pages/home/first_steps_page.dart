// Ticket FL-F4-03 — INICIO-02 Primeros pasos.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_progress.dart';

/// Página de primeros pasos con checklist de progreso (MVP Solo).
class FirstStepsPage extends StatelessWidget {
  const FirstStepsPage({
    super.key,
    this.steps = const [],
    this.completedCount = 0,
    this.stepDone,
    this.onStepTap,
  });

  final List<String> steps;
  final int completedCount;

  /// Estado por paso derivado de repositorios. Si es null se usa el
  /// prefijo de [completedCount] (compatibilidad con tests existentes).
  final List<bool>? stepDone;
  final ValueChanged<int>? onStepTap;

  @override
  Widget build(BuildContext context) {
    final total = steps.length;
    final flags = stepDone ??
        List<bool>.generate(total, (index) => index < completedCount);
    final doneCount = flags.where((done) => done).length;
    final progress = total > 0 ? (doneCount / total * 100).round() : 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Primeros pasos')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SfProgress(
                value: progress.toDouble(),
                label: 'Progreso',
              ),
              const SizedBox(height: 16),
              Text('$doneCount de $total pasos completados'),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: steps.length,
                  itemBuilder: (context, index) {
                    final done = index < flags.length && flags[index];
                    return ListTile(
                      leading: Icon(
                        done ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: done ? Colors.green : Colors.grey,
                      ),
                      title: Text(steps[index]),
                      onTap: onStepTap != null ? () => onStepTap!(index) : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
