// Ticket FL-F1-16 — Caché local con Drift.
// Refs: Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §6;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sgfidm_mobile/data/local/app_database.dart';

void main() {
  group('AppDatabase — caché local con Drift', () {
    test('write-then-read (write-through)', () async {
      final db = AppDatabase.inMemory();
      await db.write(
        'usuarios',
        'usr-001',
        <String, dynamic>{'nombre': 'Ana', 'rol': 'propietario'},
      );
      final data = await db.read('usuarios', 'usr-001');
      expect(data, isNotNull);
      expect(data!['nombre'], 'Ana');
      expect(data['rol'], 'propietario');
      await db.close();
    });

    test('readAll filtra por colección', () async {
      final db = AppDatabase.inMemory();
      await db.write('productos', 'p1', <String, dynamic>{'nombre': 'Café'});
      await db.write('productos', 'p2', <String, dynamic>{'nombre': 'Té'});
      await db.write('usuarios', 'u1', <String, dynamic>{'nombre': 'Ana'});
      final productos = await db.readAll('productos');
      expect(productos, hasLength(2));
      final usuarios = await db.readAll('usuarios');
      expect(usuarios, hasLength(1));
      await db.close();
    });

    test('read devuelve null para inexistente', () async {
      final db = AppDatabase.inMemory();
      final data = await db.read('usuarios', 'no-existe');
      expect(data, isNull);
      await db.close();
    });

    test('delete elimina el registro', () async {
      final db = AppDatabase.inMemory();
      await db.write('config', 'tema', <String, dynamic>{'modo': 'claro'});
      await db.delete('config', 'tema');
      final data = await db.read('config', 'tema');
      expect(data, isNull);
      await db.close();
    });

    test('sobrevive a reinicios (mismo archivo)', () async {
      final dir = Directory.systemTemp;
      final path = p.join(
        dir.path,
        'sgfidm_test_${DateTime.now().millisecondsSinceEpoch}.db',
      );
      final db1 = AppDatabase.forFile(path);
      await db1.write('config', 'tema', <String, dynamic>{'modo': 'claro'});
      await db1.close();

      final db2 = AppDatabase.forFile(path);
      final data = await db2.read('config', 'tema');
      await db2.close();
      expect(data, isNotNull);
      expect(data!['modo'], 'claro');

      await File(path).delete();
    });

    test('cola de escrituras offline', () async {
      final db = AppDatabase.inMemory();
      await db.enqueueWrite(
        'pedidos',
        'ped-001',
        <String, dynamic>{'items': 2},
      );
      expect(db.pendingWrites, hasLength(1));
      await db.flushQueue();
      expect(db.pendingWrites, isEmpty);
      final data = await db.read('pedidos', 'ped-001');
      expect(data, isNotNull);
      expect(data!['items'], 2);
      await db.close();
    });
  });
}
