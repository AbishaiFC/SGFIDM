// Ticket FL-F1-05 — modelos de dashboard, notificaciones y reportes.
// Datos tomados de la fuente única assets/data/seed.json (FL-F1-01).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart';

Map<String, dynamic> _seed() =>
    json.decode(File('assets/data/seed.json').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> _first(Map<String, dynamic> seed, String resource) =>
    (seed[resource] as List<dynamic>).first as Map<String, dynamic>;

List<Map<String, dynamic>> _list(Map<String, dynamic> seed, String resource) =>
    (seed[resource] as List<dynamic>)
        .map((dynamic e) => (e as Map).cast<String, dynamic>())
        .toList();

void main() {
  test('WidgetDefinition distingue critical/optional y hace round-trip', () {
    final Map<String, dynamic> seed = _seed();
    final List<WidgetDefinition> widgets = _list(
      seed,
      'widgets',
    ).map(WidgetDefinition.fromJson).toList();

    expect(widgets, hasLength(10));

    final WidgetDefinition cashStatus = widgets.firstWhere(
      (WidgetDefinition w) => w.key == WidgetKey.cashStatus,
    );
    expect(cashStatus.kind, WidgetKind.critical);
    expect(cashStatus.canBeDeleted, isFalse);
    expect(cashStatus.presets, contains(BusinessPreset.independiente));

    final WidgetDefinition salesToday = widgets.firstWhere(
      (WidgetDefinition w) => w.key == WidgetKey.salesToday,
    );
    expect(salesToday.kind, WidgetKind.optional);
    expect(salesToday.canBeDeleted, isTrue);

    final WidgetDefinition outOfStock = WidgetDefinition.fromJson(
      <String, dynamic>{
        ...cashStatus.toJson(),
        'key': 'out-of-stock',
        'kind': 'optional',
        'route': '/inventory/alerts',
      },
    );
    expect(outOfStock.key, WidgetKey.outOfStock);
    expect(outOfStock.toJson()['key'], 'out-of-stock');
    expect(outOfStock.route, '/inventory/alerts');
  });

  test('WidgetPreference, indicadores, alertas, tour y celebración', () {
    final Map<String, dynamic> seed = _seed();

    final WidgetPreference pref = WidgetPreference.fromJson(
      _first(seed, 'widget-preferences'),
    );
    expect(pref.accountCode, 'EMP-003');
    expect(pref.order.first, WidgetKey.cashStatus);
    expect(pref.hidden, isEmpty);
    expect(pref.deleted, isEmpty);
    expect(
      WidgetPreference.fromJson(pref.toJson()).order,
      containsAllInOrder(<WidgetKey>[
        WidgetKey.cashStatus,
        WidgetKey.requiresAttention,
      ]),
    );

    final List<DashboardIndicator> indicators = _list(
      seed,
      'dashboard-indicators',
    ).map(DashboardIndicator.fromJson).toList();
    expect(indicators, hasLength(4));
    expect(indicators.first.range, DateRangeKey.hoy);
    expect(
      DashboardIndicator.fromJson(indicators.first.toJson()).value,
      r'$6,240',
    );

    final List<DashboardAlert> alerts = _list(
      seed,
      'dashboard-alerts',
    ).map(DashboardAlert.fromJson).toList();
    expect(alerts, hasLength(3));
    expect(alerts.first.priority, NotificationPriority.alta);
    expect(alerts.last.priority, NotificationPriority.media);

    const TourProgress tour = TourProgress(
      accountCode: 'EMP-003',
      roleCode: 'ROL-ADMIN',
      completed: false,
      skipped: false,
      step: 2,
    );
    expect(TourProgress.fromJson(tour.toJson()).step, 2);

    const CelebrationState celebration = CelebrationState(
      accountCode: 'EMP-003',
      consumed: false,
    );
    expect(celebration.durationMs, 5000);
    expect(CelebrationState.fromJson(celebration.toJson()).consumed, isFalse);

    const TopProduct top = TopProduct(
      productCode: 'PROD-018',
      label: 'Café de altura',
      units: 12,
      amount: 2220,
    );
    expect(TopProduct.fromJson(top.toJson()).units, 12);
  });

  test(
    'Notification y NotificationPreferences respetan prioridades y 90 días',
    () {
      final Map<String, dynamic> seed = _seed();
      final List<Notification> notifications = _list(
        seed,
        'notifications',
      ).map(Notification.fromJson).toList();

      expect(notifications, hasLength(3));
      expect(Notification.retentionDays, 90);

      final Notification high = notifications.first;
      expect(high.priority, NotificationPriority.alta);
      expect(high.state, NotificationState.generada);
      expect(high.canDiscard, isFalse);
      expect(high.sourceEntity?.module, '05');
      expect(high.aggregateKey, 'bajo-stock:SUC-001');
      expect(Notification.fromJson(high.toJson()).code, 'NOT-101');

      final Notification medium = notifications.last;
      expect(medium.priority, NotificationPriority.media);
      expect(medium.state, NotificationState.leida);
      expect(medium.canDiscard, isTrue);

      final Notification resolvedLow = Notification.fromJson(<String, dynamic>{
        ...medium.toJson(),
        'priority': 'baja',
        'state': 'resuelta',
      });
      expect(resolvedLow.priority, NotificationPriority.baja);
      expect(resolvedLow.canDiscard, isFalse);

      final NotificationPreferences prefs = NotificationPreferences.fromJson(
        _first(seed, 'notification-preferences'),
      );
      expect(prefs.ownerOnly, isTrue);
      expect(prefs.channels.first.channel, NotificationChannel.inApp);
      expect(prefs.channels[1].comingSoon, isTrue);
      expect(prefs.types.first.locked, isTrue);
      expect(prefs.thresholds.aggregationHours, 24);
      expect(prefs.thresholds.discardRegenerationDays, 7);
      expect(prefs.thresholds.retentionDays, 90);
      expect(prefs.thresholds.isValid, isTrue);

      final NotificationThresholds outOfRange = NotificationThresholds.fromJson(
        <String, dynamic>{
          'aggregationHours': 2,
          'discardRegenerationDays': 20,
          'retentionDays': 90,
        },
      );
      expect(outOfRange.isValid, isFalse);
    },
  );

  test('ReportContextHeader, ReportDefinition, ExportRequest y ExportRecord (90 días)', () {
    final Map<String, dynamic> seed = _seed();

    final List<ReportDefinition> definitions = _list(
      seed,
      'report-definitions',
    ).map(ReportDefinition.fromJson).toList();
    expect(definitions, hasLength(4));
    expect(definitions.first.code, ReportKey.rep02);
    expect(definitions.last.code, ReportKey.rep05);

    const ReportContextHeader header = ReportContextHeader(
      period: '2026-12-01..2026-12-07',
      branches: <String>['SUC-001'],
      filters: <ReportFilterEntry>[
        ReportFilterEntry(key: 'cashier', label: 'Cajero', value: 'EMP-004'),
      ],
      generatedAt: '2026-12-07T09:00:00.000Z',
      userCode: 'EMP-003',
      currency: 'MXN',
    );

    const ExportRequest request = ExportRequest(
      reportCode: ReportKey.rep02,
      format: ExportFormat.csv,
      separator: ',',
      includeTotals: true,
      header: header,
      rowCount: 1284,
    );
    expect(request.maxRows, 50000);
    expect(request.exceedsMaxRows, isFalse);

    final ExportRequest restoredRequest = ExportRequest.fromJson(
      request.toJson(),
    );
    expect(restoredRequest.header.filters.single.value, 'EMP-004');
    expect(restoredRequest.format, ExportFormat.csv);

    final ExportRequest oversized = ExportRequest.fromJson(<String, dynamic>{
      ...request.toJson(),
      'rowCount': 50001,
    });
    expect(oversized.exceedsMaxRows, isTrue);

    final ExportRecord exportRecord = ExportRecord.fromJson(
      _first(seed, 'exports'),
    );
    expect(ExportRecord.retentionDays, 90);
    expect(exportRecord.code, 'EXP-010');
    expect(exportRecord.format, ExportFormat.xlsx);
    expect(exportRecord.status, ExportStatus.retenida);
    expect(ExportRecord.fromJson(exportRecord.toJson()).rowCount, 1284);
  });

  test(
    'AuditEvent aplica regla B13 (sensitive/previous/next) y catálogo §13.3',
    () {
      final Map<String, dynamic> seed = _seed();
      final List<AuditEvent> events = _list(
        seed,
        'audit',
      ).map(AuditEvent.fromJson).toList();

      expect(AuditedActions.all, hasLength(39));
      expect(AuditedActions.all.toSet(), hasLength(39));

      final AuditEvent priceChange = events.first;
      expect(priceChange.code, 'AUD-014');
      expect(priceChange.action, AuditedActions.prodPriceChange);
      expect(priceChange.result, AuditResult.ok);
      expect(priceChange.sensitive, isTrue);
      expect(priceChange.includesValueDiff, isTrue);
      expect(priceChange.previousValue, 175);
      expect(priceChange.nextValue, 185);
      expect(AuditEvent.fromJson(priceChange.toJson()).nextValue, 185);

      final AuditEvent roleChange = events.last;
      expect(roleChange.previousValue, <String>['reports.view']);
      expect(roleChange.nextValue, <String>['reports.view', 'report.export']);

      final AuditEvent nonSensitive = AuditEvent.fromJson(<String, dynamic>{
        'code': 'AUD-099',
        'module': '00',
        'action': AuditedActions.authLogin,
        'actorCode': 'EMP-003',
        'result': 'ok',
        'sensitive': false,
        'previousValue': 'ignored',
        'nextValue': 'ignored',
        'createdAt': '2026-12-07T09:00:00.000Z',
      });
      expect(nonSensitive.sensitive, isFalse);
      expect(nonSensitive.includesValueDiff, isFalse);
      expect(nonSensitive.previousValue, isNull);
      expect(nonSensitive.nextValue, isNull);
      expect(nonSensitive.toJson().containsKey('previousValue'), isFalse);
      expect(nonSensitive.toJson().containsKey('nextValue'), isFalse);
    },
  );

  test('Valores wire desconocidos o inválidos fallan explícitamente', () {
    final Map<String, dynamic> seed = _seed();
    expect(
      () => WidgetDefinition.fromJson(<String, dynamic>{
        ..._first(seed, 'widgets'),
        'kind': 'mandatory',
      }),
      throwsFormatException,
    );
    expect(
      () => Notification.fromJson(<String, dynamic>{
        ..._first(seed, 'notifications'),
        'priority': 'critica',
      }),
      throwsFormatException,
    );
    expect(
      () => ExportRequest.fromJson(<String, dynamic>{
        'reportCode': 'rep-02',
        'format': 'csv',
        'separator': '|',
        'includeTotals': false,
        'header': <String, dynamic>{
          'period': 'hoy',
          'branches': <String>['SUC-001'],
          'filters': <dynamic>[],
          'generatedAt': '2026-12-07T09:00:00.000Z',
          'userCode': 'EMP-003',
          'currency': 'MXN',
        },
        'rowCount': 10,
      }),
      throwsFormatException,
    );
  });
}
