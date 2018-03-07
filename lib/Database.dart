import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'Data.dart';
/**
 * Kunjan - Try to write provider so you can map it to concrete Note item. That will help you to manage state
 * Try not to use row-query, row-insert whenver possible. As it did make things easy but you are losing the check
 * Create database delete method so it will make things easy when you messed up
 */

class DatabaseClient {
  Database _db;
  Future<String> getPath() async{
    Directory path = await getApplicationDocumentsDirectory();
    String p = join(path.path, "chabarkhi.db");
    return p;
  }
  Future createDatabase(var dbPath) async {
    var db = await openDatabase(dbPath, version: 1, onCreate: createTables);
    return db;
  }
  Future openDB() async {
    Directory path = await getApplicationDocumentsDirectory();
    String dbPath = join(path.path, "chabarkhi.db");
    print('database created');
    _db = await openDatabase(dbPath);
    print('database opened');
    print('$_db');
    return _db;
  }
  Future closeDB() async {
    return _db.close();
  }
  
  Future insertNotes(DataNotes dn) async{
    await this.openDB();
    dn.id = await _db.insert("notes", dn.toMap());
    await this.closeDB();
    return dn;
  }

  Future createTables(Database db, int version) async {
    await db.execute("""CREATE TABLE notes (id INTEGER autoincrement, title TEXT NOT NULL ,)""");
    print('notes table created');
  }
  // Future updateNotes(DataNotes dn) async{
  //   var count = Sqflite.firstIntValue(await _db.rawQuery("SELECT COUNT(*) FROM user WHERE username = ?", [dn.note]));
  //   if (count == 0) {
  //     dn.id = await _db.insert("notes", dn.toMap());
  //   } else {
  //     await _db.update("user", dn.toMap(), where: "id = ?", whereArgs: [dn.id]);
  //   }

  //   return dn;
  // }

  // Future insertNotes() async{

  // }

  // Future<String> getPath() async {
  //   Directory path = await getApplicationDocumentsDirectory();
  //   return join(path.path, "chabarkhi.db");
  // }
  // Future openDB() async {
  //   Directory path = await getApplicationDocumentsDirectory();
  //   String dbPath = join(path.path, "chabarkhi.db");
  //   print('database created');
  //   _db = await openDatabase(dbPath,onCreate: createTables);
  //   print('database opened');
  //   print('$_db');
  //   return _db;
  // }

  // // Future<void> create() async {
  // //   // print('database created');
  // //   // var dbPath = await getPath();
  // //   // deleteDatabase(dbPath);
  // //   print("Database deleted");
  // //   var db = await openDatabase(dbPath, version: 1, onCreate: createTables);
  // //   print('$db');
  // // }

  // Future fetchDataRaw() async {
  //   var dbPath = await getPath();
  //   var db = await openDatabase(dbPath);
  //   var result = await db.query("notes");
  //   print(result);
  //   return result;
  // }

  

  // Future insertData(String s) async {
  //   var dbPath = await getPath();
  //   var db = await openDatabase(dbPath);
  //   String query = 'INSERT INTO notes (title) VALUES("$s")';
  //   await db.rawInsert(query);
  //   var result = await db.query("notes");
  //   print(result);
  //   print('value inserted');
  // }
}
