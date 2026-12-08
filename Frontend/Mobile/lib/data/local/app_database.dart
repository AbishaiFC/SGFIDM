// Ticket FL-F1-16 — Caché local con Drift.
// Refs: Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §6.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class AppDatabase {
  final QueryExecutor _executor;
  final QueryExecutorUser _user;

  AppDatabase(this._executor, this._user);

  static Future<AppDatabase> production() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'sgfidm.db'));
    final db = NativeDatabase(file);
    return AppDatabase(db, _DbUser());
  }

  static AppDatabase inMemory() {
    final db = NativeDatabase.memory();
    return AppDatabase(db, _DbUser());
  }

  static AppDatabase forFile(String path) {
    final db = NativeDatabase(File(path));
    return AppDatabase(db, _DbUser());
  }

  static const String _tableName = 'app_collection_entry';

  Future<void> _open() async {
    await _executor.ensureOpen(_user);
  }

  Future<void> _ensureTable() async {
    await _open();
    await _executor.runCustom('''
      CREATE TABLE IF NOT EXISTS $_tableName (
        collection TEXT NOT NULL,
        code TEXT NOT NULL,
        data TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        PRIMARY KEY (collection, code)
      )
    ''');
  }

  Future<Map<String, dynamic>?> read(String collection, String code) async {
    await _ensureTable();
    final rows = await _executor.runSelect(
      'SELECT data FROM $_tableName WHERE collection = ? AND code = ?',
      [collection, code],
    );
    if (rows.isEmpty) {
      return null;
    }
    return _decodeRow(rows.first);
  }

  Future<List<Map<String, dynamic>>> readAll(String collection) async {
    await _ensureTable();
    final rows = await _executor.runSelect(
      'SELECT data FROM $_tableName WHERE collection = ? ORDER BY updatedAt DESC',
      [collection],
    );
    return rows.map(_decodeRow).toList();
  }

  Future<void> write(String collection, String code, Map<String, dynamic> data) async {
    await _ensureTable();
    final now = DateTime.now().toUtc().toIso8601String();
    await _executor.runCustom(
      '''
      INSERT OR REPLACE INTO $_tableName (collection, code, data, updatedAt)
      VALUES (?, ?, ?, ?)
      ''',
      [collection, code, json.encode(data), now],
    );
  }

  Future<void> delete(String collection, String code) async {
    await _ensureTable();
    await _executor.runDelete(
      'DELETE FROM $_tableName WHERE collection = ? AND code = ?',
      [collection, code],
    );
  }

  Future<void> clearCollection(String collection) async {
    await _ensureTable();
    await _executor.runDelete(
      'DELETE FROM $_tableName WHERE collection = ?',
      [collection],
    );
  }

  final List<PendingWrite> _pendingWrites = <PendingWrite>[];

  List<PendingWrite> get pendingWrites => _pendingWrites;

  Future<void> enqueueWrite(
    String collection,
    String code,
    Map<String, dynamic> data,
  ) async {
    await write(collection, code, data);
    _pendingWrites.add(PendingWrite(collection, code, data));
  }

  Future<void> flushQueue() async {
    _pendingWrites.clear();
  }

  Future<void> close() async {
    await _executor.close();
  }

  Map<String, dynamic> _decodeRow(Map<String, Object?> row) {
    final String dataJson = row['data'] as String;
    return json.decode(dataJson) as Map<String, dynamic>;
  }
}

class PendingWrite {
  final String collection;
  final String code;
  final Map<String, dynamic> data;

  PendingWrite(this.collection, this.code, this.data);
}

class _DbUser implements QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {
    // no-op: tablas creadas manualmente vía CREATE TABLE IF NOT EXISTS
  }
}
