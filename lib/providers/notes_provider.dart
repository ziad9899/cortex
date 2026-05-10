import 'package:flutter/foundation.dart';

import '../data/models/note.dart';
import '../data/notes_repository.dart';

/// Owns the live list. Mutations go through the repo, then the provider
/// rebuilds from the box so the UI always reflects what's on disk.
class NotesProvider extends ChangeNotifier {
  NotesProvider(this._repo) {
    _refresh();
  }

  final NotesRepository _repo;
  List<Note> _notes = const [];

  List<Note> get notes => _notes;
  int get count => _notes.length;

  void _refresh() {
    _notes = _repo.all();
    notifyListeners();
  }

  Note? byId(String id) {
    for (final n in _notes) {
      if (n.id == id) return n;
    }
    return null;
  }

  Future<Note> add(String text, {NoteKind? kind}) async {
    final n = await _repo.create(text, kind: kind);
    _refresh();
    return n;
  }

  Future<void> update(Note n) async {
    await _repo.update(n);
    _refresh();
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    _refresh();
  }

  Future<void> clearAll() async {
    await _repo.clearAll();
    _refresh();
  }
}
