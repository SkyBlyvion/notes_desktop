import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import 'notes_controller.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _editorCtrl = TextEditingController();
  bool _selfChange = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _editorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<NotesController>();
    final selected = c.selected;

    // Sync editor text when selection changes
    final currentText = _editorCtrl.text;
    final nextText = selected?.content ?? '';
    if (!_selfChange && currentText != nextText) {
      _editorCtrl.text = nextText;
      _editorCtrl.selection = TextSelection.collapsed(offset: _editorCtrl.text.length);
    }

    final isTrash = c.showTrash;

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            SizedBox(
              width: 360,
              child: _Sidebar(
                searchCtrl: _searchCtrl,
                onSearchChanged: c.setQuery,
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  _TopBar(
                    isTrash: isTrash,
                    canRestore: selected?.isDeleted ?? false,
                    canPin: selected != null && !(selected.isDeleted),
                    pinned: selected?.pinned ?? false,
                    onNew: c.createNote,
                    onDelete: c.deleteSelected,
                    onToggleTrash: c.toggleTrash,
                    onTogglePinned: c.togglePinned,
                    onRestore: c.restoreSelected,
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: selected == null
                        ? const Center(child: Text('Aucune note'))
                        : Padding(
                            padding: const EdgeInsets.all(12),
                            child: _Editor(
                              title: selected.title,
                              updatedAtMs: selected.updatedAtMs,
                              readOnly: isTrash,
                              controller: _editorCtrl,
                              onChanged: (txt) {
                                _selfChange = true;
                                c.editContent(txt);
                                _selfChange = false;
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.searchCtrl,
    required this.onSearchChanged,
  });

  final TextEditingController searchCtrl;
  final void Function(String) onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<NotesController>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: TextField(
            controller: searchCtrl,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Rechercher',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: c.loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.separated(
                  itemCount: c.notes.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final n = c.notes[i];
                    final selectedId = c.selected?.id;
                    final selected = selectedId == n.id;

                    return InkWell(
                      onTap: () => c.select(n),
                      child: Container(
                        color: selected ? Theme.of(context).colorScheme.surfaceContainerHighest : null,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (n.pinned && !n.isDeleted)
                              Padding(
                                padding: const EdgeInsets.only(right: 8, top: 2),
                                child: Icon(Icons.push_pin, size: 16, color: Theme.of(context).colorScheme.primary),
                              )
                            else
                              const SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    n.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    c.noteExcerpt(n),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              formatDateTimeMs(n.updatedAtMs),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.isTrash,
    required this.canRestore,
    required this.canPin,
    required this.pinned,
    required this.onNew,
    required this.onDelete,
    required this.onToggleTrash,
    required this.onTogglePinned,
    required this.onRestore,
  });

  final bool isTrash;
  final bool canRestore;
  final bool canPin;
  final bool pinned;

  final VoidCallback onNew;
  final VoidCallback onDelete;
  final VoidCallback onToggleTrash;
  final VoidCallback onTogglePinned;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Text(
            isTrash ? 'Corbeille' : 'Notes',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Nouvelle note',
            onPressed: onNew,
            icon: const Icon(Icons.note_add),
          ),
          IconButton(
            tooltip: pinned ? 'Désépingler' : 'Épingler',
            onPressed: canPin ? onTogglePinned : null,
            icon: const Icon(Icons.push_pin),
          ),
          IconButton(
            tooltip: isTrash ? 'Supprimer définitivement' : 'Mettre à la corbeille',
            onPressed: onDelete,
            icon: Icon(isTrash ? Icons.delete_forever : Icons.delete),
          ),
          if (isTrash)
            IconButton(
              tooltip: 'Restaurer',
              onPressed: canRestore ? onRestore : null,
              icon: const Icon(Icons.restore),
            ),
          IconButton(
            tooltip: isTrash ? 'Voir notes' : 'Voir corbeille',
            onPressed: onToggleTrash,
            icon: Icon(isTrash ? Icons.notes : Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({
    required this.title,
    required this.updatedAtMs,
    required this.readOnly,
    required this.controller,
    required this.onChanged,
  });

  final String title;
  final int updatedAtMs;
  final bool readOnly;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Modifié: ${formatDateTimeMs(updatedAtMs)}',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            onChanged: onChanged,
            maxLines: null,
            expands: true,
            decoration: InputDecoration(
              hintText: readOnly ? 'Lecture seule (corbeille)' : 'Écris ici…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.all(12),
            ),
            textAlignVertical: TextAlignVertical.top,
          ),
        ),
      ],
    );
  }
}