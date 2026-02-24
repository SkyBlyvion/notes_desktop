import 'dart:math';

import '../domain/note.dart';
import 'app_db.dart';

class NotesRepository {
  NotesRepository(this._appDb);

  final AppDb _appDb;

  Future<List<Note>> listNotes({
    required String query,
    required bool includeDeleted,
  }) async {
    final db = _appDb.db;

    final where = <String>[];
    final args = <Object?>[];

    if (!includeDeleted) {
      where.add('deletedAtMs IS NULL');
    }

    if (query.trim().isNotEmpty) {
      where.add('(title LIKE ? OR content LIKE ?)');
      final q = '%${query.trim()}%';
      args.add(q);
      args.add(q);
    }

    final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';

    // pinned first, then updated desc
    final rows = await db.rawQuery('''
SELECT * FROM notes
$whereSql
ORDER BY pinned DESC, updatedAtMs DESC
''', args);

    return rows.map(Note.fromMap).toList();
  }

  Future<Note?> getById(String id) async {
    final db = _appDb.db;
    final rows = await db.query('notes', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Note.fromMap(rows.first);
  }

  Future<Note> createEmptyNote() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = _uuidLike();
    final note = Note(
      id: id,
      title: 'Nouvelle note',
      content: '',
      createdAtMs: now,
      updatedAtMs: now,
      pinned: false,
      deletedAtMs: null,
    );

    final db = _appDb.db;
    await db.insert('notes', note.toMap());
    return note;
  }

  Future<void> updateNote(Note note) async {
    final db = _appDb.db;
    await db.update('notes', note.toMap(), where: 'id = ?', whereArgs: [note.id]);
  }

  Future<void> setPinned(String id, bool pinned) async {
    final db = _appDb.db;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.update(
      'notes',
      {'pinned': pinned ? 1 : 0, 'updatedAtMs': now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> softDelete(String id) async {
    final db = _appDb.db;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.update(
      'notes',
      {'deletedAtMs': now, 'updatedAtMs': now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> restore(String id) async {
    final db = _appDb.db;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.update(
      'notes',
      {'deletedAtMs': null, 'updatedAtMs': now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> hardDelete(String id) async {
    final db = _appDb.db;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  // UUID-like, good enough for local MVP.
  String _uuidLike() {
    final r = Random.secure();
    String hex(int n) => n.toRadixString(16).padLeft(2, '0');
    final bytes = List<int>.generate(16, (_) => r.nextInt(256));
    return [
      bytes.sublist(0, 4).map(hex).join(),
      bytes.sublist(4, 6).map(hex).join(),
      bytes.sublist(6, 8).map(hex).join(),
      bytes.sublist(8, 10).map(hex).join(),
      bytes.sublist(10, 16).map(hex).join(),
    ].join('-');
  }
}