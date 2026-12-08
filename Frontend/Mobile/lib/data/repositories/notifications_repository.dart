// Ticket FL-F1-15 — Repositorio de notificaciones.
// Refs: Docs/01-Specs/Specs_v2.3.md §11.2; Figma 190:3067;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:dio/dio.dart';

import '../../domain/entities/engagement.dart';
import '../remote/api_client.dart';

// ---------------------------------------------------------------------------
// Errores tipados
// ---------------------------------------------------------------------------

enum NotificationErrorCode {
  notFound,
  cannotDiscardHighPriority,
  preferencesLockedForNonOwner,
  network,
  server,
  unknown,
}

class NotificationException implements Exception {
  const NotificationException({
    required this.code,
    required this.message,
    this.statusCode,
    this.cause,
  });

  final NotificationErrorCode code;
  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'NotificationException(${code.name}): $message';
}

// ---------------------------------------------------------------------------
// Contrato abstracto
// ---------------------------------------------------------------------------

abstract interface class NotificationsRepository {
  // --- Notificaciones ---

  /// Lista notificaciones del usuario, filtrando por sus sucursales asignadas
  /// (§11.2: cada usuario ve solo notificaciones de sus sucursales asignadas).
  Future<List<Notification>> listNotifications({
    required List<String> assignedBranchCodes,
    NotificationState? state,
    NotificationPriority? priority,
    bool activeOnly = false,
  });

  Future<Notification?> getNotification(NotificationCode code);

  /// NOT-02: abrir el detalle marca la notificación como leída (§11.2).
  Future<Notification> markAsRead(NotificationCode code);

  /// Descarta una notificación Media/Baja.
  /// Lanza [NotificationException.cannotDiscardHighPriority] para Alta (§11.2).
  Future<Notification> discard(NotificationCode code);

  /// Marca todas las notificaciones no leídas de las sucursales asignadas
  /// como leídas.
  Future<List<Notification>> markAllAsRead({
    required List<String> assignedBranchCodes,
  });

  /// Devuelve el recuento de notificaciones no leídas (badge de campana).
  Future<int> unreadCount({required List<String> assignedBranchCodes});

  // --- Preferencias (NOT-03) ---

  /// Solo el Propietario puede modificar preferencias (§11.2).
  /// [isOwner] false → lanza [NotificationException.preferencesLockedForNonOwner].
  Future<NotificationPreferences> getPreferences();

  Future<NotificationPreferences> updatePreferences({
    required NotificationPreferences preferences,
    required bool isOwner,
  });

  // --- Agregación (§11.2) ---

  /// Busca una notificación existente con el mismo [aggregateKey] creada
  /// dentro de la ventana [aggregationHours] (por defecto 24 h).
  /// Devuelve null si no hay ninguna que agregar.
  Future<Notification?> findAggregate({
    required String aggregateKey,
    int aggregationHours = NotificationThresholds.maxAggregationHours,
  });
}

// ---------------------------------------------------------------------------
// Implementación HTTP sobre ApiClient (Dio)
// ---------------------------------------------------------------------------

class HttpNotificationsRepository implements NotificationsRepository {
  HttpNotificationsRepository({required ApiClient apiClient})
    : _api = apiClient;

  final ApiClient _api;

  // -------------------------------------------------------------------------
  // Notificaciones
  // -------------------------------------------------------------------------

  @override
  Future<List<Notification>> listNotifications({
    required List<String> assignedBranchCodes,
    NotificationState? state,
    NotificationPriority? priority,
    bool activeOnly = false,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.notifications}',
    );
    Iterable<Notification> notifications = _asMapList(response.data)
        .map(Notification.fromJson);

    // §11.2: solo sucursales asignadas al usuario.
    notifications = notifications.where(
      (Notification n) => assignedBranchCodes.contains(n.branchCode),
    );

    if (state != null) {
      notifications = notifications.where((Notification n) => n.state == state);
    }
    if (priority != null) {
      notifications = notifications.where(
        (Notification n) => n.priority == priority,
      );
    }
    // activeOnly: excluye descartadas y resueltas.
    if (activeOnly) {
      notifications = notifications.where(
        (Notification n) =>
            n.state != NotificationState.descartada &&
            n.state != NotificationState.resuelta,
      );
    }
    return notifications.toList();
  });

  @override
  Future<Notification?> getNotification(NotificationCode code) =>
      _guard(() async {
        try {
          final Response<dynamic> response = await _api.get(
            '/${ApiResources.notifications}/$code',
          );
          if (response.data == null) return null;
          return Notification.fromJson(_asMap(response.data));
        } on DioException catch (e) {
          if (e.response?.statusCode == 404) return null;
          rethrow;
        }
      });

  @override
  Future<Notification> markAsRead(NotificationCode code) => _guard(() async {
    final Notification? existing = await getNotification(code);
    if (existing == null) {
      throw NotificationException(
        code: NotificationErrorCode.notFound,
        message: 'Notificación $code no encontrada.',
      );
    }
    // Idempotente: si ya está leída, devolverla sin PATCH adicional.
    if (existing.state == NotificationState.leida || existing.readAt != null) {
      return existing;
    }

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.notifications}/$code',
      data: <String, dynamic>{
        'state': 'leida',
        'readAt': now,
        'updatedAt': now,
      },
    );
    return Notification.fromJson(_asMap(response.data));
  });

  @override
  Future<Notification> discard(NotificationCode code) => _guard(() async {
    final Notification? existing = await getNotification(code);
    if (existing == null) {
      throw NotificationException(
        code: NotificationErrorCode.notFound,
        message: 'Notificación $code no encontrada.',
      );
    }
    // §11.2: prioridad Alta nunca se puede descartar.
    if (!existing.canDiscard) {
      throw const NotificationException(
        code: NotificationErrorCode.cannotDiscardHighPriority,
        message: 'Las notificaciones de prioridad Alta no se pueden descartar.',
      );
    }

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.notifications}/$code',
      data: <String, dynamic>{
        'state': 'descartada',
        'discardedAt': now,
        'updatedAt': now,
      },
    );
    return Notification.fromJson(_asMap(response.data));
  });

  @override
  Future<List<Notification>> markAllAsRead({
    required List<String> assignedBranchCodes,
  }) => _guard(() async {
    final List<Notification> unread = await listNotifications(
      assignedBranchCodes: assignedBranchCodes,
      state: NotificationState.generada,
    );

    final List<Notification> updated = <Notification>[];
    for (final Notification n in unread) {
      updated.add(await markAsRead(n.code));
    }
    return updated;
  });

  @override
  Future<int> unreadCount({required List<String> assignedBranchCodes}) =>
      _guard(() async {
        final List<Notification> unread = await listNotifications(
          assignedBranchCodes: assignedBranchCodes,
          state: NotificationState.generada,
        );
        return unread.length;
      });

  // -------------------------------------------------------------------------
  // Preferencias
  // -------------------------------------------------------------------------

  @override
  Future<NotificationPreferences> getPreferences() => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.notificationPreferences}',
    );
    // La semilla devuelve un único objeto (no lista).
    final Object? data = response.data;
    if (data is List) {
      if (data.isEmpty) {
        return _defaultPreferences();
      }
      return NotificationPreferences.fromJson(
        (data.first as Map).cast<String, dynamic>(),
      );
    }
    if (data is Map) {
      return NotificationPreferences.fromJson(data.cast<String, dynamic>());
    }
    return _defaultPreferences();
  });

  @override
  Future<NotificationPreferences> updatePreferences({
    required NotificationPreferences preferences,
    required bool isOwner,
  }) => _guard(() async {
    // §11.2: solo el Propietario puede modificar preferencias.
    if (!isOwner) {
      throw const NotificationException(
        code: NotificationErrorCode.preferencesLockedForNonOwner,
        message: 'Solo el Propietario puede modificar las preferencias de notificaciones.',
      );
    }

    // Las preferencias de Alta son bloqueadas: se mantienen enabled=true.
    final List<NotificationPreference> sanitizedTypes = preferences.types.map((
      NotificationPreference t,
    ) {
      if (t.locked) {
        return NotificationPreference(
          type: t.type,
          enabled: true,
          locked: true,
        );
      }
      return t;
    }).toList();

    final NotificationPreferences sanitized = NotificationPreferences(
      ownerOnly: preferences.ownerOnly,
      channels: preferences.channels,
      types: sanitizedTypes,
      thresholds: preferences.thresholds,
    );

    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.notificationPreferences}',
      data: sanitized.toJson(),
    );
    final Object? data = response.data;
    if (data is List) {
      return NotificationPreferences.fromJson(
        (data.first as Map).cast<String, dynamic>(),
      );
    }
    return NotificationPreferences.fromJson(_asMap(data));
  });

  // -------------------------------------------------------------------------
  // Agregación (§11.2: mismo tipo + sucursal en ventana 24 h)
  // -------------------------------------------------------------------------

  @override
  Future<Notification?> findAggregate({
    required String aggregateKey,
    int aggregationHours = NotificationThresholds.maxAggregationHours,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.notifications}',
    );
    final List<Notification> all = _asMapList(response.data)
        .map(Notification.fromJson)
        .toList();

    final DateTime windowStart = DateTime.now().toUtc().subtract(
      Duration(hours: aggregationHours),
    );

    for (final Notification n in all) {
      if (n.aggregateKey != aggregateKey) continue;
      if (n.state == NotificationState.descartada ||
          n.state == NotificationState.resuelta) {
        continue;
      }
      final DateTime created = DateTime.parse(n.createdAt);
      if (created.isAfter(windowStart)) {
        return n;
      }
    }
    return null;
  });

  // -------------------------------------------------------------------------
  // Helpers privados
  // -------------------------------------------------------------------------

  /// Preferencias por defecto cuando el store no tiene ningún registro.
  static NotificationPreferences
  _defaultPreferences() => NotificationPreferences(
    ownerOnly: true,
    channels: <NotificationChannelPreference>[
      const NotificationChannelPreference(
        channel: NotificationChannel.inApp,
        enabled: true,
      ),
    ],
    types: <NotificationPreference>[
      const NotificationPreference(type: 'alta', enabled: true, locked: true),
      const NotificationPreference(type: 'media', enabled: true, locked: false),
      const NotificationPreference(type: 'baja', enabled: true, locked: false),
    ],
    thresholds: const NotificationThresholds(
      aggregationHours: 24,
      discardRegenerationDays: 7,
    ),
  );

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map) return data.cast<String, dynamic>();
    throw const NotificationException(
      code: NotificationErrorCode.server,
      message: 'Respuesta de notificaciones inválida.',
    );
  }

  List<Map<String, dynamic>> _asMapList(Object? data) {
    if (data is List) {
      return data
          .map((dynamic item) => (item as Map).cast<String, dynamic>())
          .toList();
    }
    throw const NotificationException(
      code: NotificationErrorCode.server,
      message: 'Lista de notificaciones inválida.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on NotificationException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw NotificationException(
        code: NotificationErrorCode.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }

  NotificationException _mapDioError(DioException error) {
    final int? status = error.response?.statusCode;
    final Object? data = error.response?.data;
    final String message = (data is Map && data['message'] is String)
        ? data['message'] as String
        : (error.message ?? 'Error en repositorio de notificaciones');

    if (status == 404) {
      return NotificationException(
        code: NotificationErrorCode.notFound,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status != null && status >= 500) {
      return NotificationException(
        code: NotificationErrorCode.server,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return NotificationException(
        code: NotificationErrorCode.network,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    return NotificationException(
      code: NotificationErrorCode.unknown,
      message: message,
      statusCode: status,
      cause: error,
    );
  }
}
