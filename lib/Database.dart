import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
// import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'data.dart';
class DatabaseClient {
  Database db;
  Future create() async {
    Directory path = await getApplicationDocumentsDirectory();
    String dbPath = join(path.path, "chabarkhi.db");

    print('database created');
    db = await openDatabase(dbPath, version: 1,onCreate: createDatabase);
    print(db);
  }
  fetchDataRaw() async{
    return print(await db.rawQuery("select * from notes"));
  }
  Future createDatabase(Database db, int version) async {
    await db.execute("""CREATE TABLE notes ( title TEXT NOT NULL)""");
    print('notes table created');
  }
  Future insertData(String s) async{
    String query = "INSERT INTO notes Values('"+s+"')";
    await db.query(query);
    String q = "select * from notes";
    await db.query(q);
    List<Map> list = await db.rawQuery('SELECT * FROM Test');
    print(list);
    print('value inserted');
  }
  // v
}