import 'package:hive/hive.dart';

/// Five quiet shapes for what a thought might be.
enum NoteKind { work, idea, goal, reflect, task }

extension NoteKindCodec on NoteKind {
  String get id => name;
  static NoteKind fromId(String? s) {
    return NoteKind.values.firstWhere(
      (k) => k.name == s,
      orElse: () => NoteKind.idea,
    );
  }
}

class Note {
  Note({
    required this.id,
    required this.text,
    required this.kind,
    required this.createdAt,
    this.linkedIds = const [],
    this.summary,
    this.suggestion,
  });

  final String id;
  String text;
  NoteKind kind;
  DateTime createdAt;
  List<String> linkedIds;
  String? summary;
  String? suggestion;

  Note copyWith({
    String? text,
    NoteKind? kind,
    DateTime? createdAt,
    List<String>? linkedIds,
    String? summary,
    String? suggestion,
  }) {
    return Note(
      id: id,
      text: text ?? this.text,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      linkedIds: linkedIds ?? this.linkedIds,
      summary: summary ?? this.summary,
      suggestion: suggestion ?? this.suggestion,
    );
  }
}

/// Manual Hive adapter — keeps build_runner out of the loop.
class NoteAdapter extends TypeAdapter<Note> {
  @override
  final int typeId = 1;

  @override
  Note read(BinaryReader reader) {
    final fieldsCount = reader.readByte();
    final fields = <int, dynamic>{
      for (var i = 0; i < fieldsCount; i++) reader.readByte(): reader.read(),
    };
    return Note(
      id: fields[0] as String,
      text: fields[1] as String,
      kind: NoteKindCodec.fromId(fields[2] as String?),
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[3] as int),
      linkedIds: List<String>.from(fields[4] as List? ?? const []),
      summary: fields[5] as String?,
      suggestion: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Note obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.text)
      ..writeByte(2)..write(obj.kind.id)
      ..writeByte(3)..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(4)..write(obj.linkedIds)
      ..writeByte(5)..write(obj.summary)
      ..writeByte(6)..write(obj.suggestion);
  }
}
