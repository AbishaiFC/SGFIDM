// Ticket FL-F1-01 — validación de la fuente única de datos mock.
// Dispositivo base: Android 360 × 800 dp (este test ejecuta en el harness FL-F0-02).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const List<String> expectedResources = <String>[
  'business',
  'branches',
  'payment-methods',
  'employees',
  'accounts',
  'roles',
  'permissions',
  'sessions',
  'terminals',
  'products',
  'categories',
  'price-history',
  'stock',
  'inventory-movements',
  'transfers',
  'stock-alerts',
  'sales',
  'pending-sales',
  'returns',
  'cash-sessions',
  'cash-movements',
  'incomes',
  'expenses',
  'finance-categories',
  'notifications',
  'notification-preferences',
  'report-definitions',
  'exports',
  'audit',
  'widgets',
  'widget-preferences',
  'dashboard-indicators',
  'dashboard-alerts',
  'settings',
];

Map<String, dynamic> readSeed() {
  final String raw = File('assets/data/seed.json').readAsStringSync();
  return json.decode(raw) as Map<String, dynamic>;
}

void main() {
  test('seed.json está registrado en pubspec.yaml', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('assets/data/seed.json'));
  });

  test('seed.json contiene los 34 recursos', () {
    final Map<String, dynamic> seed = readSeed();

    expect(seed.keys.length, expectedResources.length);
    for (final String resource in expectedResources) {
      expect(seed.containsKey(resource), isTrue, reason: 'Falta el recurso $resource');
      expect(seed[resource], isA<List<dynamic>>());
    }
  });

  test('seed.json incluye roles, permisos y SUC-001 implícita', () {
    final Map<String, dynamic> seed = readSeed();

    final List<dynamic> roles = seed['roles'] as List<dynamic>;
    final List<dynamic> permissions = seed['permissions'] as List<dynamic>;
    final List<dynamic> products = seed['products'] as List<dynamic>;
    final Map<String, dynamic> business = (seed['business'] as List<dynamic>).first as Map<String, dynamic>;

    expect(roles.length, 4);
    expect(roles.map((dynamic r) => (r as Map<String, dynamic>)['code']).toList(), contains('ROL-ADMIN'));
    expect(permissions.length, greaterThanOrEqualTo(36));
    for (final dynamic permission in permissions) {
      final Map<String, dynamic> p = permission as Map<String, dynamic>;
      expect(p['key'], isA<String>());
      expect(p['label'], isA<String>());
      expect(p['sensitive'], isA<bool>());
    }

    expect(business['implicitBranchCode'], 'SUC-001');
    expect(
      products.map((dynamic p) => (p as Map<String, dynamic>)['code']).toList(),
      containsAll(<String>['PROD-018', 'PROD-019', 'PROD-022', 'PROD-031', 'PROD-067']),
    );
  });
}
