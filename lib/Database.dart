import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseClient {
  Database db;
  String dbPath;
  Future create() async {
    Directory path = await getApplicationDocumentsDirectory();
    dbPath = join(path.path, "chabarkhi.db");
    print('database created');
    db = await openDatabase(dbPath, version: 1);
    print(' $db');
  }
  fetchDataRaw() async{
    return print(await db.rawQuery("select * from notes"));
  }
  Future createDatabase(Database db, int version) async {
    await db.execute("""CREATE TABLE notes ( title TEXT NOT NULL)""");
    print('notes table created');
    this.insertData('asd');
  }
   insertData(String s) async {
    // this.create();
    db = await openDatabase(dbPath, version: 1,onCreate: createDatabase);
    print(db);
     await db.transaction((txn) async {
      print('txn working');
      print(txn);
      int id1 = await txn.rawInsert(
          'INSERT INTO notes(title) VALUES("Hi")');
      print("inserted1: $id1");
      // int id2 = await txn.rawInsert(
          // 'INSERT INTO Test(name, value, num) VALUES(?, ?, ?)',
          // ["another name", 12345678, 3.1416]);
      // print("inserted2: $id2");
    });
    // String query = 'INSERT INTO notes(title) VALUES("HUY")';
    // await db.rawInsert(query);
    String q = "select * from notes";
     db.query(q);
    // List<Map> list =  db.rawQuery('SELECT * FROM Test');
    // print(list);
    print('value inserted');
  }
  // v
}