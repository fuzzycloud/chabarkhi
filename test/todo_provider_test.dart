import 'dart:io';

import 'package:chabarkhi/note_type_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('original schema survives reopening and supports CRUD', () async {
    final directory = await Directory.systemTemp.createTemp('chabarkhi-test-');
    final file = path.join(directory.path, 'chabarkhi.db');
    final legacy = await openDatabase(file);
    await legacy.execute(
      'CREATE TABLE todo (_id INTEGER PRIMARY KEY '
      'AUTOINCREMENT, title TEXT NOT NULL, done INTEGER NOT NULL)',
    );
    await legacy.insert('todo', {'title': 'Existing note', 'done': 0});
    await legacy.setVersion(1);
    await legacy.close();

    final provider = TodoProvider();
    await provider.openWithPath(file);
    try {
      final original = (await provider.getTodos()).single;
      expect(original.title, 'Existing note');
      expect(original.done, isFalse);
      final added = await provider.insert(Todo(title: 'New note'));
      added.title = 'Updated note';
      added.done = true;
      await provider.update(added);
      expect((await provider.getTodo(added.id!))!.done, isTrue);
      expect((await provider.getTodo(added.id!))!.title, 'Updated note');
      await provider.delete(original.id!);
      expect(await provider.getTodo(original.id!), isNull);
    } finally {
      await provider.close();
    }
    await provider.openWithPath(file);
    expect((await provider.getTodos()).single.title, 'Updated note');
    await provider.close();
    await directory.delete(recursive: true);
  });
}
