import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../core/nlp/classifier.dart';
import '../core/nlp/similarity.dart';
import 'models/note.dart';

/// Hive-backed CRUD with quiet "AI" baked in: classifies on insert, auto-links
/// bi-directionally based on cosine similarity, and tidies references on delete.
class NotesRepository {
  NotesRepository(this._box);

  static const String boxName = 'notes';
  final Box<Note> _box;
  final Uuid _uuid = const Uuid();

  List<Note> all({bool newestFirst = true}) {
    final list = _box.values.toList();
    list.sort((a, b) =>
        newestFirst ? b.createdAt.compareTo(a.createdAt) : a.createdAt.compareTo(b.createdAt));
    return list;
  }

  Note? byId(String id) => _box.get(id);

  /// Creates a note from raw text. Classifier runs if no kind passed.
  /// Auto-links to existing similar notes (bidirectional), capped at 3.
  Future<Note> create(String text, {NoteKind? kind}) async {
    final id = _uuid.v4();
    final n = Note(
      id: id,
      text: text.trim(),
      kind: kind ?? classifyText(text),
      createdAt: DateTime.now(),
    );

    // Auto-link both directions to current pool.
    final neighbours = findRelated(n.text, _box.values, max: 3, excludeId: id);
    n.linkedIds = neighbours.map((h) => h.note.id).toList();
    await _box.put(n.id, n);

    for (final hit in neighbours) {
      final other = hit.note;
      if (!other.linkedIds.contains(n.id)) {
        other.linkedIds = [...other.linkedIds, n.id];
        await _box.put(other.id, other);
      }
    }
    return n;
  }

  Future<void> update(Note n) => _box.put(n.id, n);

  /// Removes a note and scrubs its id from any other note that linked to it,
  /// so the constellation never points at a missing star.
  Future<void> delete(String id) async {
    await _box.delete(id);
    for (final other in _box.values) {
      if (other.linkedIds.contains(id)) {
        other.linkedIds = other.linkedIds.where((l) => l != id).toList();
        await _box.put(other.id, other);
      }
    }
  }

  Future<void> clearAll() async => _box.clear();

  int get count => _box.length;

  List<Note> search(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return all();
    return all().where((n) => n.text.toLowerCase().contains(query)).toList();
  }
}
