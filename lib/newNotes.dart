import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:async';
import 'dart:io';
class NewNotes extends StatelessWidget {
  
  void addNewNote(String s){
    print(s);
  }

  void valOnChange(s){
    get() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, "demo.db");
    Database database = await openDatabase(path, version: 1,
    onCreate: (Database db, int version) async {
      await db.execute( "CREATE TABLE Test (id INTEGER PRIMARY KEY, name TEXT, value INTEGER, num REAL)");
      print('db created');
    });
    get();
    
    }
      // When creating the db, create the table
    print(s);
  }

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      appBar: new AppBar(title: new Text('New note'),),
      body: new Container(
        padding: new EdgeInsets.all(32.0),
        child: new Center(
          child: new Column(
            children: <Widget>[
              new Text('Enter your text here'),
              new TextField(
                onChanged: (String value){valOnChange(value);},
                ),
              new RaisedButton(
                child:  new Text('Add'),
                onPressed: (){addNewNote("Pressed");}
              )
            ],
          ),
        ),
      )
    );
  }
}
