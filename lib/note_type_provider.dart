import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';

const String tableTodo = 'todo';
const String columnId = '_id';
const String columnTitle = 'title';
const String columnDone = 'done';

class Todo {
  Todo({this.id, required this.title, this.done = false});

  Todo.fromMap(Map<String, Object?> map)
    : id = map[columnId] as int?,
      title = map[columnTitle] as String,
      done = map[columnDone] == 1;

  int? id;
  String title;
  bool done;

  Map<String, Object?> toMap() => {
    if (id != null) columnId: id,
    columnTitle: title,
    columnDone: done ? 1 : 0,
  };
}

class TodoProvider {
  late Database db;

  Future<void> openWithPath(String path) async {
    db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE $tableTodo (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnTitle TEXT NOT NULL,
        $columnDone INTEGER NOT NULL)
      ''');
      },
    );
  }

  Future<void> open() async => openWithPath(await DatabaseHelper.getPath());

  Future<Todo> insert(Todo todo) async {
    todo.id = await db.insert(tableTodo, todo.toMap());
    return todo;
  }

  Future<Todo?> getTodo(int id) async {
    final maps = await db.query(
      tableTodo,
      where: '$columnId = ?',
      whereArgs: [id],
    );
    return maps.isEmpty ? null : Todo.fromMap(maps.first);
  }

  Future<List<Todo>> getTodos() async {
    final maps = await db.query(tableTodo, orderBy: columnId);
    return maps.map(Todo.fromMap).toList();
  }

  Future<int> delete(int id) =>
      db.delete(tableTodo, where: '$columnId = ?', whereArgs: [id]);

  Future<int> update(Todo todo) => db.update(
    tableTodo,
    todo.toMap(),
    where: '$columnId = ?',
    whereArgs: [todo.id],
  );

  Future<void> close() => db.close();
}
