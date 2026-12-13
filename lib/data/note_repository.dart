import 'dart:math';

import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../event_sourcing/event_store.dart';
import '../models/note.dart';

class NoteRepository {
  NoteRepository({this.path});
  final String? path;
  late Database _db;
  late EventStore events;
  static const aggregate = NoteAggregate();

  Future<void> open() async {
    _db = await openDatabase(
      path ?? await DatabaseHelper.getPath(),
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await db.execute('PRAGMA secure_delete = ON');
      },
      onCreate: (db, _) async {
        await EventStore.createSchema(db);
        await db.execute('''CREATE TABLE notes (
          id TEXT PRIMARY KEY, version INTEGER NOT NULL,
          title TEXT NOT NULL, body TEXT NOT NULL, color INTEGER NOT NULL,
          pinned INTEGER NOT NULL, archived INTEGER NOT NULL,
          trashed INTEGER NOT NULL, is_list INTEGER NOT NULL,
          items_json TEXT NOT NULL, created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL)
        ''');
        await db.execute(
          'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
      },
    );
    events = EventStore(_db);
  }

  Future<List<Note>> load() async => (await _db.query(
    'notes',
    orderBy: 'pinned DESC, updated_at DESC, id DESC',
  )).map(Note.fromMap).toList();

  Future<Note> save(Note note) async {
    final id = note.id ?? _newId();
    final rows = await _db.query('notes', where: 'id = ?', whereArgs: [id]);
    final current = rows.isEmpty ? null : Note.fromMap(rows.single);
    if ((current?.version ?? 0) != note.version) {
      throw VersionConflict(note.version, current?.version ?? 0);
    }
    final pending = aggregate.decide(current, note.copyWith(id: id));
    if (pending.isEmpty) return current!;
    Note? next = current;
    await events.append(
      streamId: id,
      expectedVersion: note.version,
      events: pending,
      project: (tx, stored) async {
        for (final event in stored) {
          next = aggregate.apply(next, event);
        }
        await tx.insert(
          'notes',
          next!.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      },
    );
    return next!;
  }

  Future<List<Note>> history(String id) async {
    Note? state;
    final versions = <Note>[];
    for (final event in await events.read(id)) {
      state = aggregate.apply(state, event);
      versions.add(state);
    }
    return versions.reversed.toList();
  }

  Future<void> rebuildProjection() => _db.transaction((tx) async {
    final states = <String, Note?>{};
    for (final row in await tx.query('events', orderBy: 'position')) {
      final event = StoredEvent.fromMap(row);
      states[event.streamId] = aggregate.apply(states[event.streamId], event);
    }
    await tx.delete('notes');
    for (final state in states.values) {
      await tx.insert('notes', state!.toMap());
    }
  });

  Future<void> delete(Note note) async {
    if (!note.trashed) {
      throw StateError('Move a note to trash before deleting it.');
    }
    await events.purge(
      streamId: note.id!,
      expectedVersion: note.version,
      removeProjection: (tx) async {
        await tx.delete('notes', where: 'id = ?', whereArgs: [note.id]);
      },
    );
  }

  Future<Map<String, String>> settings() async => {
    for (final row in await _db.query('settings'))
      row['key'] as String: row['value'] as String,
  };
  Future<void> setSetting(String key, String value) async {
    await _db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> close() => _db.close();
  String _newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
