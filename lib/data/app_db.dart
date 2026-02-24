import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDb {
  Database? _db;

  Database get db {
    final d = _db;
    if (d == null) {
      throw StateError('Database not opened. Call open() first.');
    }
    return d;
  }

  Future<void> open() async {
    if (_db != null) return;

    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);

    final path = '${dir.path}${Platform.pathSeparator}notes.db';

    _db = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        // reliability
        await db.execute('PRAGMA journal_mode=WAL;');
        await db.execute('PRAGMA foreign_keys=ON;');
        await db.execute('PRAGMA synchronous=NORMAL;');
      },
      onCreate: (db, _) async {
        await db.execute('''
CREATE TABLE notes (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  createdAtMs INTEGER NOT NULL,
  updatedAtMs INTEGER NOT NULL,
  pinned INTEGER NOT NULL DEFAULT 0,
  deletedAtMs INTEGER NULL
);
''');

        await db.execute('CREATE INDEX idx_notes_updated ON notes(updatedAtMs DESC);');
        await db.execute('CREATE INDEX idx_notes_pinned ON notes(pinned DESC);');
        await db.execute('CREATE INDEX idx_notes_deleted ON notes(deletedAtMs);');
      },
    );
  }

  Future<void> close() async {
    final d = _db;
    if (d == null) return;
    await d.close();
    _db = null;
  }
}