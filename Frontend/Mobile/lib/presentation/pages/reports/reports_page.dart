// Ticket FL-F4-14 — REP-01 Centro de reportes.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/widgets/patterns/p8_report_header.dart';

/// Página del centro de reportes (MVP Solo).
class ReportsPage extends StatelessWidget {
  const ReportsPage({
    super.key,
    this.reports = const [],
    this.onReportTap,
    this.canExport = false,
    this.onExportTap,
    this.errorMessage,
    this.noticeMessage,
  });

  final List<String> reports;
  final ValueChanged<int>? onReportTap;

  /// Solo si el permiso `report.export` está autorizado (G11).
  final bool canExport;
  final ValueChanged<int>? onExportTap;
  final String? errorMessage;
  final String? noticeMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes')),
      body: SafeArea(
        child: Column(
          children: [
            const SfReportHeader(title: 'Centro de reportes'),
            if (errorMessage != null)
              Padding(
                padding: EdgeInsets.fromLTRB(context.spacing.lg, context.spacing.md, context.spacing.lg, context.shape.none),
                child: Text(
                  errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (noticeMessage != null)
              Padding(
                padding: EdgeInsets.fromLTRB(context.spacing.lg, context.spacing.md, context.spacing.lg, context.shape.none),
                child: Text(noticeMessage!),
              ),
            Expanded(
              child: reports.isEmpty
                  ? const Center(child: Text('Sin reportes'))
                  : ListView.builder(
                      itemCount: reports.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(reports[index]),
                          trailing: canExport && onExportTap != null
                              ? IconButton(
                                  icon: const Icon(Icons.download),
                                  tooltip: 'Exportar',
                                  onPressed: () => onExportTap!(index),
                                )
                              : null,
                          onTap: onReportTap != null
                              ? () => onReportTap!(index)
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
