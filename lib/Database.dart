import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

/**
 * Kunjan - Try to write provider so you can map it to concrete Note item. That will help you to manage state
 * Try not to use row-query, row-insert whenver possible. As it did make things easy but you are losing the check
 * Create database delete method so it will make things easy when you messed up
 */

class DatabaseClient {
  // Database db; // no global variable to manage

  Future<String> getPath() async {
    Directory path = await getApplicationDocumentsDirectory();
    return join(path.path, "chabarkhi.db");
  }

//Call this on application start - Make sure not to call delete method. It is for testing purpose only.
//Else database would be deleted everytime application starts
  Future<void> create() async {
    print('database created');
    var dbPath = await getPath();
    print("Database deleted");
    var db = await openDatabase(dbPath, version: 1, onCreate: createDatabase);
    print('$db');
  }

  Future fetchDataRaw() async {
    var dbPath = await getPath();
    var db = await openDatabase(dbPath);
    var result = await db.query("notes");
    print(result);
    return result;
  }

  Future createDatabase(Database db, int version) async {
    await db.execute("""CREATE TABLE notes ( title TEXT NOT NULL)""");
    print('notes table created');
    // this.insertData('asd');
  }

  Future insertData(String s) async {
    // this.create();
    var dbPath = await getPath();
    var db = await openDatabase(dbPath);
    // await db.transaction((txn) async {
    //   print('txn working');
    //   print(txn);
    //   int id1 = await txn.rawInsert('INSERT INTO notes(title) VALUES("Hi")');
    //   print("inserted1: $id1");
    //   // int id2 = await txn.rawInsert(
    //   // 'INSERT INTO Test(name, value, num) VALUES(?, ?, ?)',
    //   // ["another name", 12345678, 3.1416]);
    //   // print("inserted2: $id2");
    // });
    String query = 'INSERT INTO notes (title) VALUES("$s")';
    await db.rawInsert(query);
    // String q = "SELECT * FROM notes";
    var result = await db.query("notes");
    // List<Map> list =  db.rawQuery('SELECT * FROM Test');
    // print(list);
    print(result);
    print('value inserted');
  }
  // v
}
