import '../event_sourcing/event_store.dart';

import 'dart:convert';

class CheckItem {
  const CheckItem({required this.id, required this.text, this.done = false});
  final String id;
  final String text;
  final bool done;

  CheckItem copyWith({String? text, bool? done}) =>
      CheckItem(id: id, text: text ?? this.text, done: done ?? this.done);

  Map<String, Object> toJson() => {'id': id, 'text': text, 'done': done};
  factory CheckItem.fromJson(Map<String, dynamic> json) => CheckItem(
    id: json['id'] as String,
    text: json['text'] as String,
    done: json['done'] as bool? ?? false,
  );
}

class Note {
  Note({
    this.id,
    this.version = 0,
    this.title = '',
    this.body = '',
    this.color = 0,
    this.pinned = false,
    this.archived = false,
    this.trashed = false,
    this.isList = false,
    List<CheckItem> items = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : items = List.unmodifiable(items),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String? id;
  final int version;
  final String title;
  final String body;
  final int color;
  final bool pinned;
  final bool archived;
  final bool trashed;
  final bool isList;
  final List<CheckItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isEmpty =>
      title.trim().isEmpty &&
      body.trim().isEmpty &&
      items.every((item) => item.text.trim().isEmpty);
  int get completedCount => items.where((item) => item.done).length;
  String get displayTitle => title.trim().isEmpty ? 'Untitled' : title;
  String get searchableText =>
      '$title $body ${items.map((e) => e.text).join(' ')}'.toLowerCase();

  Note copyWith({
    String? id,
    int? version,
    String? title,
    String? body,
    int? color,
    bool? pinned,
    bool? archived,
    bool? trashed,
    bool? isList,
    List<CheckItem>? items,
    DateTime? updatedAt,
  }) => Note(
    id: id ?? this.id,
    version: version ?? this.version,
    title: title ?? this.title,
    body: body ?? this.body,
    color: color ?? this.color,
    pinned: pinned ?? this.pinned,
    archived: archived ?? this.archived,
    trashed: trashed ?? this.trashed,
    isList: isList ?? this.isList,
    items: items ?? this.items,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'version': version,
    'title': title,
    'body': body,
    'color': color,
    'pinned': pinned ? 1 : 0,
    'archived': archived ? 1 : 0,
    'trashed': trashed ? 1 : 0,
    'is_list': isList ? 1 : 0,
    'items_json': jsonEncode(items.map((e) => e.toJson()).toList()),
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
  };

  factory Note.fromMap(Map<String, Object?> map) => Note(
    id: map['id'] as String,
    version: map['version'] as int,
    title: map['title'] as String,
    body: map['body'] as String,
    color: map['color'] as int,
    pinned: map['pinned'] == 1,
    archived: map['archived'] == 1,
    trashed: map['trashed'] == 1,
    isList: map['is_list'] == 1,
    items: (jsonDecode(map['items_json'] as String) as List)
        .map((e) => CheckItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
  );
}

class NoteAggregate implements Aggregate<Note?, Note> {
  const NoteAggregate();
  @override
  List<EventData> decide(Note? state, Note command) {
    if (command.color < 0 || command.color > 5) {
      throw ArgumentError('Invalid paper color');
    }
    if (state == null) return [EventData('note.created', command.toMap())];
    final before = state.toMap(), after = command.toMap();
    final changes = <EventData>[];
    const content = ['title', 'body', 'is_list', 'items_json'];
    if (content.any((key) => before[key] != after[key])) {
      changes.add(
        EventData('note.content_changed', {
          for (final key in content) key: after[key],
        }),
      );
    }
    for (final field in ['color', 'pinned', 'archived', 'trashed']) {
      if (before[field] != after[field]) {
        changes.add(EventData('note.${field}_changed', {field: after[field]}));
      }
    }
    return changes;
  }

  @override
  Note apply(Note? state, StoredEvent event) {
    const known = {
      'note.created',
      'note.content_changed',
      'note.color_changed',
      'note.pinned_changed',
      'note.archived_changed',
      'note.trashed_changed',
    };
    if (event.event.schemaVersion != 1 || !known.contains(event.event.type)) {
      throw FormatException('Unsupported note event ${event.event.type}');
    }
    if (state == null && event.event.type != 'note.created') {
      throw const FormatException('A note stream must begin with note.created');
    }
    if (event.version != (state?.version ?? 0) + 1) {
      throw const FormatException('A note event is missing or out of order');
    }
    return Note.fromMap({
      ...?state?.toMap(),
      ...event.event.data,
      'id': event.streamId,
      'version': event.version,
      'updated_at': event.recordedAt.millisecondsSinceEpoch,
    });
  }
}
