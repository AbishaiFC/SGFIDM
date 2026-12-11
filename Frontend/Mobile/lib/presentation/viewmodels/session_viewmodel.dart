// Ticket FL-F1-17 — ViewModel de sesión, rol y permisos.
// Refs: Docs/01-Specs/Specs_v2.3.md §1.2, §1.8, §5;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §6.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/usecases/permissions_policy.dart';

class SessionViewModel {
  SessionViewModel(this._auth);

  static const PermissionsPolicy _permissionsPolicy = PermissionsPolicy();

  final AuthRepository _auth;

  AuthUser? _user;
  Session? _session;
  Role? _role;
  Account? _account;

  Future<void> load() async {
    _user = await _auth.getCurrentUser();
    _session = await _auth.getCurrentSession();
  }

  void setSessionData({required Role role, required Account account}) {
    _role = role;
    _account = account;
  }

  bool get isAuthenticated => _session != null && _session!.isActive;

  String? get activeBranch => _session?.activeBranchCode;

  bool get shouldBlockOperations => _account?.isBlocked ?? false;

  bool get usesImplicitBranch {
    final branches = _user?.branches ?? <String>[];
    return branches.isNotEmpty && branches.length <= 1;
  }

  SalesScope get salesFilter => _role?.scope.sales ?? SalesScope.own;

  bool get showCosts => _role?.scope.showCosts ?? false;

  bool get canExport => can(PermissionKeys.reportExport);

  bool get canEditRole =>
      _role != null && _permissionsPolicy.canEdit(_role!);

  bool get canDeleteRole =>
      _role != null && _permissionsPolicy.canDelete(_role!);

  bool can(PermissionKey permission) =>
      _role?.permissions.contains(permission) ?? false;
}

final sessionViewModelProvider = Provider.family<SessionViewModel, AuthRepository>(
  (ref, auth) => SessionViewModel(auth),
);
