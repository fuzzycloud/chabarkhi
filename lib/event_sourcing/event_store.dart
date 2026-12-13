import 'dart:convert';

import 'package:sqflite/sqflite.dart';

class EventData {
  const EventData(this.type, this.data, {this.schemaVersion = 1});
  final String type;
  final Map<String, Object?> data;
  final int schemaVersion;
}

class StoredEvent {
  const StoredEvent({
    required this.position,
    required this.streamId,
    required this.version,
    required this.event,
    required this.recordedAt,
  });
  final int position;
  final String streamId;
  final int version;
  final EventData event;
  final DateTime recordedAt;

  factory StoredEvent.fromMap(Map<String, Object?> row) => StoredEvent(
    position: row['position'] as int,
    streamId: row['stream_id'] as String,
    version: row['version'] as int,
    event: EventData(
      row['type'] as String,
      Map<String, Object?>.from(jsonDecode(row['data'] as String) as Map),
      schemaVersion: row['schema_version'] as int,
    ),
    recordedAt: DateTime.fromMillisecondsSinceEpoch(row['recorded_at'] as int),
  );
}

abstract interface class Aggregate<State, Command> {
  List<EventData> decide(State state, Command command);
  State apply(State state, StoredEvent event);
}

class VersionConflict implements Exception {
  const VersionConflict(this.expected, this.actual);
  final int expected;
  final int actual;
  @override
  String toString() => 'Version conflict: expected $expected, found $actual';
}

/// Small Katha-inspired core. Expected version is the LAST committed version;
/// zero means no stream. Event append and read-model updates commit together.
class EventStore {
  EventStore(this.database);
  final Database database;

  static Future<void> createSchema(DatabaseExecutor db) async {
    await db.execute(
      'CREATE TABLE streams (id TEXT PRIMARY KEY, version INTEGER NOT NULL)',
    );
    await db.execute('''CREATE TABLE events (
      position INTEGER PRIMARY KEY AUTOINCREMENT, stream_id TEXT NOT NULL,
      version INTEGER NOT NULL, type TEXT NOT NULL, schema_version INTEGER NOT NULL,
      data TEXT NOT NULL, recorded_at INTEGER NOT NULL,
      UNIQUE(stream_id, version),
      FOREIGN KEY(stream_id) REFERENCES streams(id) ON DELETE CASCADE)
    ''');
  }

  Future<List<StoredEvent>> append({
    required String streamId,
    required int expectedVersion,
    required List<EventData> events,
    required Future<void> Function(Transaction, List<StoredEvent>) project,
  }) => database.transaction((tx) async {
    final actual = await _version(tx, streamId);
    if (actual != expectedVersion) {
      throw VersionConflict(expectedVersion, actual);
    }
    if (events.isEmpty) return <StoredEvent>[];
    if (actual == 0) await tx.insert('streams', {'id': streamId, 'version': 0});
    final stored = <StoredEvent>[];
    final now = DateTime.now();
    for (final event in events) {
      final version = actual + stored.length + 1;
      final position = await tx.insert('events', {
        'stream_id': streamId,
        'version': version,
        'type': event.type,
        'schema_version': event.schemaVersion,
        'data': jsonEncode(event.data),
        'recorded_at': now.millisecondsSinceEpoch,
      });
      stored.add(
        StoredEvent(
          position: position,
          streamId: streamId,
          version: version,
          event: event,
          recordedAt: now,
        ),
      );
    }
    await tx.update(
      'streams',
      {'version': actual + stored.length},
      where: 'id = ?',
      whereArgs: [streamId],
    );
    await project(tx, stored);
    return stored;
  });

  Future<List<StoredEvent>> read(String streamId) async =>
      (await database.query(
        'events',
        where: 'stream_id = ?',
        whereArgs: [streamId],
        orderBy: 'version',
      )).map(StoredEvent.fromMap).toList();

  /// Privacy erasure deliberately removes a stream instead of appending a tombstone.
  Future<void> purge({
    required String streamId,
    required int expectedVersion,
    required Future<void> Function(Transaction) removeProjection,
  }) => database.transaction((tx) async {
    final actual = await _version(tx, streamId);
    if (actual != expectedVersion) {
      throw VersionConflict(expectedVersion, actual);
    }
    await removeProjection(tx);
    await tx.delete('streams', where: 'id = ?', whereArgs: [streamId]);
  });

  Future<int> _version(DatabaseExecutor tx, String streamId) async {
    final rows = await tx.query(
      'streams',
      where: 'id = ?',
      whereArgs: [streamId],
    );
    return rows.isEmpty ? 0 : rows.single['version'] as int;
  }
}
