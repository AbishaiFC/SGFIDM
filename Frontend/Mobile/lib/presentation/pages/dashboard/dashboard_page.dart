// Ticket FL-F4-04 — INICIO-03 Dashboard operativo.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_empty_state.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_indicator_card.dart';

/// Página de dashboard operativo (MVP Solo).
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.indicators = const [],
    this.alerts = const [],
    this.activities = const [],
    this.period = 'Hoy',
    this.onPeriodChanged,
    this.isEmpty = false,
  });

  final List<DashboardIndicator> indicators;
  final List<String> alerts;
  final List<String> activities;
  final String period;
  final ValueChanged<String>? onPeriodChanged;
  final bool isEmpty;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class DashboardIndicator {
  const DashboardIndicator({
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    if (widget.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard')),
        body: const SfEmptyState(
          title: 'Sin datos',
          message: 'No hay actividad para mostrar',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Period filter (Wrap: a 320 dp los chips no desbordan).
              Wrap(
                spacing: 8.0,
                children: ['Hoy', 'Semana', 'Mes'].map((p) {
                  return ChoiceChip(
                    label: Text(p),
                    selected: widget.period == p,
                    onSelected: (_) => widget.onPeriodChanged?.call(p),
                  );
                }).toList(),
              ),
              SizedBox(height: context.spacing.lg),
              // Indicators grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  mainAxisExtent: 112,
                ),
                itemCount: widget.indicators.length,
                itemBuilder: (context, index) {
                  final ind = widget.indicators[index];
                  return SfIndicatorCard(
                    eyebrow: ind.label,
                    value: ind.value,
                  );
                },
              ),
              SizedBox(height: context.spacing.lg),
              // Alerts
              if (widget.alerts.isNotEmpty) ...[
                const Text('Alertas', style: TextStyle(fontWeight: FontWeight.bold)),
                ...widget.alerts.map((a) => ListTile(title: Text(a))),
              ],
              // Activity
              if (widget.activities.isNotEmpty) ...[
                const Text('Actividad reciente', style: TextStyle(fontWeight: FontWeight.bold)),
                ...widget.activities.map((a) => ListTile(title: Text(a))),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
