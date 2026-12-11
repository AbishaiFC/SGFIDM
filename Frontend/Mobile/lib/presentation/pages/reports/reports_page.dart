// Ticket FL-F4-14 — REP-01 Centro de reportes.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/presentation/widgets/patterns/p8_report_header.dart';

/// Página del centro de reportes (MVP Solo).
class ReportsPage extends StatelessWidget {
  const ReportsPage({
    super.key,
    this.reports = const [],
    this.onReportTap,
  });

  final List<String> reports;
  final ValueChanged<int>? onReportTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes')),
      body: SafeArea(
        child: Column(
          children: [
            const SfReportHeader(title: 'Centro de reportes'),
            Expanded(
              child: reports.isEmpty
                  ? const Center(child: Text('Sin reportes'))
                  : ListView.builder(
                      itemCount: reports.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(reports[index]),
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
