// Ticket FL-F1-18 — ViewModel del dashboard.
// Refs: Docs/01-Specs/Specs_v2.3.md §3.5-3.9;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sgfidm_mobile/data/repositories/dashboard_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class DashboardViewModel {
  DashboardViewModel(this._dashboardRepository, this._session);

  final DashboardRepository _dashboardRepository;
  final SessionViewModel _session;

  String? _accountCode;
  BusinessPreset? _businessPreset;

  List<DashboardIndicator> _indicators = const [];
  List<DashboardAlert> _alerts = const [];
  List<WidgetDefinition> _widgetDefinitions = const [];
  WidgetPreference? _preferences;

  List<DashboardIndicator> get indicators => _indicators;

  List<DashboardAlert> get alerts => _alerts;

  bool get canCustomize => _session.can(PermissionKeys.widgetsCustomize);

  List<WidgetKey> get widgetOrder {
    if (_preferences != null) return _preferences!.order;
    return _widgetDefinitions.map((WidgetDefinition w) => w.key).toList();
  }

  List<WidgetDefinition> get widgets {
    final preset = _businessPreset;
    if (preset == null) return const [];
    final visibleKeys = <WidgetKey>{};
    for (final WidgetDefinition w in _widgetDefinitions) {
      if (!w.presets.contains(preset)) continue;
      if (w.requiredPermission != null &&
          !_session.can(w.requiredPermission!)) {
        continue;
      }
      if (_preferences?.hidden.contains(w.key) ?? false) continue;
      if (_preferences?.deleted.contains(w.key) ?? false) continue;
      visibleKeys.add(w.key);
    }
    return widgetOrder
        .where((WidgetKey key) => visibleKeys.contains(key))
        .map((WidgetKey key) =>
            _widgetDefinitions.firstWhere((WidgetDefinition w) => w.key == key))
        .toList();
  }

  void setAccountCode(String accountCode) => _accountCode = accountCode;

  void setBusinessPreset(BusinessPreset preset) => _businessPreset = preset;

  Future<void> load({DateRangeKey range = DateRangeKey.hoy}) async {
    _indicators = await _dashboardRepository.getIndicators(range: range);
    _alerts = await _dashboardRepository.getAlerts();
    _widgetDefinitions = await _dashboardRepository.listWidgetDefinitions();
    if (_accountCode != null) {
      _preferences = await _dashboardRepository.getPreferences(_accountCode!);
    }
  }

  Future<WidgetPreference> hideWidget({required WidgetKey widgetKey}) async {
    if (_accountCode == null) {
      throw const DashboardException(
        code: DashboardErrorCode.notFound,
        message: 'Cuenta no configurada.',
      );
    }
    return _dashboardRepository.hideWidget(
      accountCode: _accountCode!,
      widgetKey: widgetKey,
    );
  }

  Future<WidgetPreference> restoreWidget({required WidgetKey widgetKey}) async {
    if (_accountCode == null) {
      throw const DashboardException(
        code: DashboardErrorCode.notFound,
        message: 'Cuenta no configurada.',
      );
    }
    return _dashboardRepository.restoreWidget(
      accountCode: _accountCode!,
      widgetKey: widgetKey,
    );
  }

  Future<WidgetPreference> reorderWidgets({
    required List<WidgetKey> order,
  }) async {
    if (_accountCode == null) {
      throw const DashboardException(
        code: DashboardErrorCode.notFound,
        message: 'Cuenta no configurada.',
      );
    }
    return _dashboardRepository.reorderWidgets(
      accountCode: _accountCode!,
      order: order,
    );
  }

  Future<WidgetPreference> resetToPreset({
    required BusinessPreset preset,
  }) async {
    if (_accountCode == null) {
      throw const DashboardException(
        code: DashboardErrorCode.notFound,
        message: 'Cuenta no configurada.',
      );
    }
    return _dashboardRepository.resetToPreset(
      accountCode: _accountCode!,
      preset: preset,
    );
  }
}

final dashboardViewModelProvider = Provider.family<
  DashboardViewModel,
  (DashboardRepository, SessionViewModel)
>(
  (ref, deps) => DashboardViewModel(deps.$1, deps.$2),
);
