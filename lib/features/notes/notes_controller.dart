import 'package:flutter/foundation.dart';

import '../../core/debounce.dart';
import '../../core/format.dart';
import '../../data/notes_repository.dart';
import '../../domain/note.dart';

class NotesController extends ChangeNotifier {
  NotesController(this._repo);

  final NotesRepository _repo;

  final Debounce _saveDebounce = Debounce(const Duration(milliseconds: 450));

  List<Note> _notes = const [];
  Note? _selected;
  bool _loading = false;
  bool _showTrash = false;
  String _query = '';

  List<Note> get notes => _notes;
  Note? get selected => _selected;
  bool get loading => _loading;
  bool get showTrash => _showTrash;
  String get query => _query;

  Future<void> bootstrap() async {
    _setLoading(true);
    try {
      await refresh();
      if (_notes.isNotEmpty) {
        _selected = _notes.first;
      }
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refresh() async {
    _notes = await _repo.listNotes(query: _query, includeDeleted: _showTrash);
    // Ensure selected still exists
    if (_selected != null) {
      final match = _notes.where((n) => n.id == _selected!.id).toList();
      _selected = match.isEmpty ? (_notes.isNotEmpty ? _notes.first : null) : match.first;
    }
    notifyListeners();
  }

  void setQuery(String q) {
    _query = q;
    refresh();
  }

  void toggleTrash() {
    _showTrash = !_showTrash;
    refresh();
  }

  Future<void> createNote() async {
    final n = await _repo.createEmptyNote();
    await refresh();
    _selected = n;
    notifyListeners();
  }

  void select(Note note) {
    _selected = note;
    notifyListeners();
  }

  void editContent(String content) {
    final current = _selected;
    if (current == null) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final title = deriveTitle(content);

    final updated = current.copyWith(
      content: content,
      title: title,
      updatedAtMs: now,
      deletedAtMs: current.deletedAtMs,
    );

    _selected = updated;

    // Optimistic update in list for UI reactivity
    _notes = _notes.map((n) => n.id == updated.id ? updated : n).toList();
    notifyListeners();

    _saveDebounce.run(() async {
      await _repo.updateNote(updated);
      await refresh();
    });
  }

  Future<void> togglePinned() async {
    final current = _selected;
    if (current == null) return;
    if (current.isDeleted) return;

    final next = !current.pinned;
    await _repo.setPinned(current.id, next);

    final refreshed = await _repo.getById(current.id);
    if (refreshed != null) _selected = refreshed;
    await refresh();
  }

  Future<void> deleteSelected() async {
    final current = _selected;
    if (current == null) return;

    if (current.isDeleted) {
      // already in trash: hard delete
      await _repo.hardDelete(current.id);
    } else {
      await _repo.softDelete(current.id);
    }

    await refresh();
    _selected = _notes.isNotEmpty ? _notes.first : null;
    notifyListeners();
  }

  Future<void> restoreSelected() async {
    final current = _selected;
    if (current == null) return;
    if (!current.isDeleted) return;

    await _repo.restore(current.id);
    await refresh();
  }

  String noteExcerpt(Note n) => deriveExcerpt(n.content);

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _saveDebounce.dispose();
    super.dispose();
  }
}