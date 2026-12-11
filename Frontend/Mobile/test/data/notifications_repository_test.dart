// Ticket FL-F1-15 — Repositorio de notificaciones.
// Refs: Docs/01-Specs/Specs_v2.3.md §11.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/notifications_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart';

// ---------------------------------------------------------------------------
// Semilla mínima con notificaciones y preferencias de prueba
// ---------------------------------------------------------------------------

Map<String, dynamic> _buildSeed({
  List<Map<String, dynamic>>? notifications,
  List<Map<String, dynamic>>? preferences,
}) => <String, dynamic>{
  'notifications': notifications ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'NOT-001',
          'type': 'venta',
          'priority': 'alta',
          'branchCode': 'SUC-001',
          'title': 'Pago recibido',
          'message': 'Se registró un pago de \$18.500.',
          'state': 'generada',
          'createdAt': '2026-12-08T09:00:00.000Z',
          'aggregateKey': null,
        },
        <String, dynamic>{
          'code': 'NOT-002',
          'type': 'inventario',
          'priority': 'media',
          'branchCode': 'SUC-001',
          'title': 'Stock bajo',
          'message': 'Café de altura por debajo del mínimo.',
          'state': 'generada',
          'createdAt': '2026-12-08T09:30:00.000Z',
          'aggregateKey': 'STOCK_BAJO_SUC-001',
        },
        <String, dynamic>{
          'code': 'NOT-003',
          'type': 'inventario',
          'priority': 'media',
          'branchCode': 'SUC-001',
          'title': 'Stock bajo',
          'message': 'Grano de café por debajo del mínimo.',
          'state': 'leida',
          'createdAt': '2026-12-08T10:00:00.000Z',
          'readAt': '2026-12-08T10:05:00.000Z',
          'aggregateKey': 'STOCK_BAJO_SUC-001',
        },
        <String, dynamic>{
          'code': 'NOT-004',
          'type': 'venta',
          'priority': 'baja',
          'branchCode': 'SUC-002',
          'title': 'Promoción activa',
          'message': 'Descuento del 10 % en accesorios.',
          'state': 'generada',
          'createdAt': '2026-12-08T10:30:00.000Z',
          'aggregateKey': null,
        },
        <String, dynamic>{
          'code': 'NOT-005',
          'type': 'sistema',
          'priority': 'alta',
          'branchCode': 'SUC-002',
          'title': 'Mantenimiento',
          'message': 'Servicio no disponible esta noche.',
          'state': 'resuelta',
          'createdAt': '2026-12-07T18:00:00.000Z',
          'aggregateKey': null,
        },
        <String, dynamic>{
          'code': 'NOT-006',
          'type': 'venta',
          'priority': 'media',
          'branchCode': 'SUC-003',
          'title': 'Nueva venta',
          'message': 'Venta por \$12.000 registrada.',
          'state': 'generada',
          'createdAt': '2026-12-08T11:00:00.000Z',
          'aggregateKey': null,
        },
      ],
  'notification-preferences': preferences ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'ownerOnly': true,
          'channels': <Map<String, dynamic>>[
            <String, dynamic>{
              'channel': 'in-app',
              'enabled': true,
            },
          ],
          'types': <Map<String, dynamic>>[
            <String, dynamic>{
              'type': 'alta',
              'enabled': true,
              'locked': true,
            },
            <String, dynamic>{
              'type': 'media',
              'enabled': true,
              'locked': false,
            },
            <String, dynamic>{
              'type': 'baja',
              'enabled': true,
              'locked': false,
            },
          ],
          'thresholds': <String, dynamic>{
            'aggregationHours': 24,
            'discardRegenerationDays': 7,
            'retentionDays': 90,
          },
        },
      ],
};

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HttpNotificationsRepository — contrato', () {
    test('implementa NotificationsRepository', () {
      final NotificationsRepository repo = HttpNotificationsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
      expect(repo, isA<NotificationsRepository>());
    });
  });

  group('Notificaciones — filtrado por sucursales asignadas (§11.2)', () {
    late HttpNotificationsRepository repo;

    setUp(() {
      repo = HttpNotificationsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('listNotifications devuelve solo sucursales asignadas', () async {
      final List<Notification> all = await repo.listNotifications(
        assignedBranchCodes: <String>['SUC-001', 'SUC-002'],
      );
      expect(
        all.map((Notification n) => n.code).toSet(),
        equals(<String>{'NOT-001', 'NOT-002', 'NOT-003', 'NOT-004', 'NOT-005'}
            .toSet()),
      );
      expect(
        all.any((Notification n) => n.branchCode == 'SUC-003'),
        isFalse,
      );
    });

    test('listNotifications filtra por estado', () async {
      final List<Notification> leidas = await repo.listNotifications(
        assignedBranchCodes: <String>['SUC-001'],
        state: NotificationState.leida,
      );
      expect(leidas, hasLength(1));
      expect(leidas.first.code, 'NOT-003');
    });

    test('listNotifications filtra por prioridad', () async {
      final List<Notification> altas = await repo.listNotifications(
        assignedBranchCodes: <String>['SUC-001', 'SUC-002'],
        priority: NotificationPriority.alta,
      );
      expect(altas, hasLength(2));
      expect(
        altas.every((Notification n) => n.priority == NotificationPriority.alta),
        isTrue,
      );
    });

    test('listNotifications activeOnly excluye descartadas y resueltas', () async {
      final List<Notification> active = await repo.listNotifications(
        assignedBranchCodes: <String>['SUC-001', 'SUC-002'],
        activeOnly: true,
      );
      expect(
        active.map((Notification n) => n.code).toSet(),
        equals(<String>{'NOT-001', 'NOT-002', 'NOT-003', 'NOT-004'}.toSet()),
      );
      expect(
        active.any((Notification n) => n.state == NotificationState.resuelta),
        isFalse,
      );
      expect(
        active.any((Notification n) => n.state == NotificationState.descartada),
        isFalse,
      );
    });

    test('listNotifications devuelve lista vacía sin coincidencias', () async {
      final List<Notification> empty = await repo.listNotifications(
        assignedBranchCodes: <String>['SUC-999'],
      );
      expect(empty, isEmpty);
    });
  });

  group('Notificaciones — obtención por código', () {
    late HttpNotificationsRepository repo;

    setUp(() {
      repo = HttpNotificationsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('getNotification devuelve notificación existente', () async {
      final Notification? n = await repo.getNotification('NOT-001');
      expect(n, isNotNull);
      expect(n!.code, 'NOT-001');
      expect(n.title, 'Pago recibido');
    });

    test('getNotification devuelve null para código inexistente', () async {
      final Notification? missing = await repo.getNotification('NOT-999');
      expect(missing, isNull);
    });
  });

  group('Notificaciones — NOT-02 marcar como leída', () {
    late HttpNotificationsRepository repo;

    setUp(() {
      repo = HttpNotificationsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('markAsRead cambia estado a leída y establece readAt', () async {
      final Notification updated = await repo.markAsRead('NOT-001');
      expect(updated.state, NotificationState.leida);
      expect(updated.readAt, isNotNull);

      final Notification? fetched = await repo.getNotification('NOT-001');
      expect(fetched!.state, NotificationState.leida);
    });

    test('markAsRead es idempotente si ya está leída', () async {
      final Notification first = await repo.markAsRead('NOT-003');
      final Notification second = await repo.markAsRead('NOT-003');
      expect(second.code, first.code);
      expect(second.readAt, first.readAt);
    });

    test('markAsRead lanza notFound para código inexistente', () async {
      await expectLater(
        repo.markAsRead('NOT-999'),
        throwsA(
          isA<NotificationException>().having(
            (NotificationException e) => e.code,
            'code',
            NotificationErrorCode.notFound,
          ),
        ),
      );
    });
  });

  group('Notificaciones — descarte (prioridad Alta no descartable)', () {
    late HttpNotificationsRepository repo;

    setUp(() {
      repo = HttpNotificationsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('discard descarta notificación Media/Baja', () async {
      final Notification discarded = await repo.discard('NOT-004');
      expect(discarded.state, NotificationState.descartada);
      expect(discarded.discardedAt, isNotNull);
    });

    test('discard lanza cannotDiscardHighPriority para Alta', () async {
      await expectLater(
        repo.discard('NOT-001'),
        throwsA(
          isA<NotificationException>().having(
            (NotificationException e) => e.code,
            'code',
            NotificationErrorCode.cannotDiscardHighPriority,
          ),
        ),
      );
    });

    test('discard lanza notFound para código inexistente', () async {
      await expectLater(
        repo.discard('NOT-999'),
        throwsA(
          isA<NotificationException>().having(
            (NotificationException e) => e.code,
            'code',
            NotificationErrorCode.notFound,
          ),
        ),
      );
    });
  });

  group('Notificaciones — marcar todas como leída y conteo no leídas', () {
    late HttpNotificationsRepository repo;

    setUp(() {
      repo = HttpNotificationsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('markAllAsRead marca todas las generadas de las sucursales', () async {
      final List<Notification> updated = await repo.markAllAsRead(
        assignedBranchCodes: <String>['SUC-001'],
      );
      expect(updated, hasLength(2));
      expect(
        updated.every((Notification n) => n.state == NotificationState.leida),
        isTrue,
      );
    });

    test('unreadCount cuenta no leídas de sucursales asignadas', () async {
      final int count = await repo.unreadCount(
        assignedBranchCodes: <String>['SUC-001'],
      );
      expect(count, 2);
    });

    test('unreadCount es 0 sin notificaciones no leídas', () async {
      final int count = await repo.unreadCount(
        assignedBranchCodes: <String>['SUC-999'],
      );
      expect(count, 0);
    });
  });

  group('Preferencias — NOT-03 solo el Propietario modifica', () {
    late HttpNotificationsRepository repo;

    setUp(() {
      repo = HttpNotificationsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('getPreferences devuelve preferencias del store', () async {
      final NotificationPreferences prefs = await repo.getPreferences();
      expect(prefs.ownerOnly, isTrue);
      expect(prefs.types, hasLength(3));
      expect(
        prefs.types.firstWhere((NotificationPreference t) => t.type == 'alta')
            .locked,
        isTrue,
      );
    });

    test('updatePreferences lanza preferencesLockedForNonOwner si !isOwner',
        () async {
          await expectLater(
            repo.updatePreferences(
              preferences: await repo.getPreferences(),
              isOwner: false,
            ),
            throwsA(
              isA<NotificationException>().having(
                (NotificationException e) => e.code,
                'code',
                NotificationErrorCode.preferencesLockedForNonOwner,
              ),
            ),
          );
        });

    test('updatePreferences mantiene Alta enabled=true aunque se envíe false',
        () async {
          final NotificationPreferences prefs = await repo.getPreferences();
          final List<NotificationPreference> modifiedTypes = prefs.types.map(
            (NotificationPreference t) {
              if (t.type == 'alta') {
                return NotificationPreference(
                  type: t.type,
                  enabled: false,
                  locked: t.locked,
                );
              }
              return t;
            },
          ).toList();
          final NotificationPreferences modified = NotificationPreferences(
            ownerOnly: prefs.ownerOnly,
            channels: prefs.channels,
            types: modifiedTypes,
            thresholds: prefs.thresholds,
          );

          final NotificationPreferences saved = await repo.updatePreferences(
            preferences: modified,
            isOwner: true,
          );
          final NotificationPreference alta = saved.types.firstWhere(
            (NotificationPreference t) => t.type == 'alta',
          );
          expect(alta.enabled, isTrue);
          expect(alta.locked, isTrue);
        });
  });

  group('Agregación — ventana de 24 h por aggregateKey (§11.2)', () {
    late HttpNotificationsRepository repo;

    setUp(() {
      repo = HttpNotificationsRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('findAggregate devuelve existente dentro de la ventana', () async {
      // FL-DT-01: la semilla por defecto trae fechas fijas (2026-12-08) que
      // ya salieron de la ventana de 24 h; se siembra un NOT-002 reciente.
      final DateTime haceUnaHora = DateTime.now().toUtc().subtract(
        const Duration(hours: 1),
      );
      final List<Map<String, dynamic>> dentroVentana =
          <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'NOT-002',
          'type': 'inventario',
          'priority': 'media',
          'branchCode': 'SUC-001',
          'title': 'Stock bajo',
          'message': 'Café de altura por debajo del mínimo.',
          'state': 'generada',
          'createdAt': haceUnaHora.toIso8601String(),
          'aggregateKey': 'STOCK_BAJO_SUC-001',
        },
      ];
      final HttpNotificationsRepository repoDentro =
          HttpNotificationsRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(notifications: dentroVentana),
        ),
      );

      final Notification? aggregate = await repoDentro.findAggregate(
        aggregateKey: 'STOCK_BAJO_SUC-001',
      );
      expect(aggregate, isNotNull);
      expect(aggregate!.code, 'NOT-002');
    });

    test('findAggregate devuelve null si no hay coincidencia', () async {
      final Notification? missing = await repo.findAggregate(
        aggregateKey: 'NO_EXISTE',
      );
      expect(missing, isNull);
    });

    test('findAggregate respeta ventana de aggregationHours', () async {
      final DateTime justoDentro = DateTime.now().toUtc().subtract(
        const Duration(hours: 23),
      );
      final List<Map<String, dynamic>> recent = <Map<String, dynamic>>[
        <String, dynamic>{
          'code': 'NOT-REC',
          'type': 'venta',
          'priority': 'media',
          'branchCode': 'SUC-001',
          'title': 'Reciente',
          'message': 'msg',
          'state': 'generada',
          'createdAt': justoDentro.toIso8601String(),
          'aggregateKey': 'AGREG-REC',
        },
      ];
      final HttpNotificationsRepository repoReciente = HttpNotificationsRepository(
        apiClient: ApiClient(
          seedLoader: () async => _buildSeed(notifications: recent),
        ),
      );
      final Notification? encontrado = await repoReciente.findAggregate(
        aggregateKey: 'AGREG-REC',
      );
      expect(encontrado, isNotNull);
      expect(encontrado!.code, 'NOT-REC');
    });
  });
}
