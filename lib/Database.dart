import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'data.dart';
class DatabaseClient {
  // Database db;
  // String dbPath;
  // void createNewDb(){
    
  // }
  Future create() async {
    Directory path = await getApplicationDocumentsDirectory();
    String dbPath = join(path.path, "chabarkhi.db");

    print('database created');
    Database db = await openDatabase(dbPath, version: 1,onCreate: createDatabase);
  }
  // void createMyDB(){
  //   db.execute("""CREATE TABLE notes ( title TEXT NOT NULL,)""");
  //   print('notes table created');

  // }
  Future createDatabase(Database db, int version) async {
    await db.execute("""CREATE TABLE notes ( title TEXT NOT NULL,)""");
    print('notes table created');
  }
  // Future insertData(String s) async{
  //   String query = "INSERT INTO notes Values("+s+")";
  //   await db.execute(query);
  //   print('value inserted');
  // }
  // void insertNewData(String s){
  //   String query = "INSERT INTO notes Values("+s+")";
  //   db.execute(query);
  // }
}