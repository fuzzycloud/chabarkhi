import 'dart:io';

import 'package:chabarkhi/data/note_repository.dart';
import 'package:chabarkhi/event_sourcing/event_store.dart';
import 'package:chabarkhi/models/note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late NoteRepository repository;
  late Directory directory;
  late String path;
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('chabarkhi-events-');
    path = '${directory.path}/notes.db';
    repository = NoteRepository(path: path);
    await repository.open();
  });
  tearDown(() async {
    await repository.close();
    await directory.delete(recursive: true);
  });

  test(
    'events replay every note field and rebuild the disposable projection',
    () async {
      final first = await repository.save(
        Note(
          title: 'First',
          body: 'Private text',
          color: 2,
          isList: true,
          items: [const CheckItem(id: 'one', text: 'Buy tea')],
        ),
      );
      final second = await repository.save(
        first.copyWith(
          title: 'Changed',
          pinned: true,
          archived: true,
          items: [const CheckItem(id: 'one', text: 'Buy tea', done: true)],
        ),
      );
      expect(second.version, 4);
      expect(
        (await repository.events.read(first.id!)).map((e) => e.event.type),
        [
          'note.created',
          'note.content_changed',
          'note.pinned_changed',
          'note.archived_changed',
        ],
      );
      await repository.rebuildProjection();
      expect((await repository.load()).single.toMap(), second.toMap());
      await repository.close();
      await repository.open();
      expect((await repository.load()).single.toMap(), second.toMap());
      expect((await repository.history(first.id!)).last.body, 'Private text');
    },
  );

  test('stale edits cannot overwrite a committed note', () async {
    final original = await repository.save(Note(title: 'Original'));
    final edited = await repository.save(original.copyWith(body: 'Newer text'));
    await expectLater(
      repository.save(original.copyWith(body: 'Stale text')),
      throwsA(isA<VersionConflict>()),
    );
    expect((await repository.load()).single.toMap(), edited.toMap());
    expect((await repository.events.read(original.id!)).length, 2);
    await repository.save(edited);
    expect((await repository.events.read(original.id!)).length, 2);
  });

  test(
    'append and projection failures roll back the whole transaction',
    () async {
      await expectLater(
        repository.events.append(
          streamId: 'failure',
          expectedVersion: 0,
          events: [
            const EventData('test.created', {'secret': 'never committed'}),
          ],
          project: (tx, events) async {
            throw StateError('Projection failed');
          },
        ),
        throwsStateError,
      );
      expect(await repository.events.read('failure'), isEmpty);
      final stored = await repository.events.append(
        streamId: 'failure',
        expectedVersion: 0,
        events: [const EventData('test.created', {})],
        project: (tx, events) async {},
      );
      expect(stored.single.version, 1);
    },
  );

  test(
    'restoring an earlier version appends history instead of rewriting it',
    () async {
      final first = await repository.save(
        Note(title: 'Draft', body: 'First wording'),
      );
      final second = await repository.save(
        first.copyWith(body: 'Second wording'),
      );
      final history = await repository.history(first.id!);
      final restored = await repository.save(
        second.copyWith(body: history.last.body),
      );
      expect(restored.version, 3);
      expect((await repository.history(first.id!)).map((e) => e.body), [
        'First wording',
        'Second wording',
        'First wording',
      ]);
    },
  );

  test(
    'permanent deletion purges history and cannot be replayed back',
    () async {
      final original = await repository.save(
        Note(title: 'Erase me', body: 'Sensitive'),
      );
      await expectLater(repository.delete(original), throwsStateError);
      final trashed = await repository.save(original.copyWith(trashed: true));
      await repository.delete(trashed);
      expect(await repository.events.read(original.id!), isEmpty);
      await repository.rebuildProjection();
      expect(await repository.load(), isEmpty);
      await expectLater(
        repository.save(trashed.copyWith(trashed: false)),
        throwsA(isA<VersionConflict>()),
      );
    },
  );

  test('theme and layout preferences persist locally', () async {
    await repository.setSetting('appearance', 'dark');
    await repository.setSetting('grid', 'false');
    await repository.close();
    await repository.open();
    expect(await repository.settings(), {
      'appearance': 'dark',
      'grid': 'false',
    });
  });

  test('concurrent stream appends accept only one expected version', () async {
    final results = await Future.wait([
      for (var i = 0; i < 2; i++)
        repository.events
            .append(
              streamId: 'race',
              expectedVersion: 0,
              events: [
                EventData('test.created', {'attempt': i}),
              ],
              project: (tx, events) async {},
            )
            .then<Object>((value) => value)
            .catchError((Object error) => error),
    ]);
    expect(results.whereType<VersionConflict>().length, 1);
    expect((await repository.events.read('race')).length, 1);
  });
}
