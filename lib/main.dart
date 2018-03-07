import 'package:flutter/material.dart';
import 'package:chabarkhi/newNotes.dart';
import 'package:chabarkhi/MyHome.dart';
// import 'MyHome.dart';
import 'Database.dart';
// import 'dart:async';
// import 'dart:io';
// List<String> mylist = List();

void main() {
  DatabaseClient dc = new DatabaseClient();
  dc.create();
  runApp( MaterialApp(
    title: 'Flutter Tutorial',
    home:  Chabarkhi(),
  ));
}

/**
 * Stateless component should have event ?
*/
class Chabarkhi extends  StatelessWidget{

  void youpressedit(String s){
    print(s);
  }
  @override
  Widget build(BuildContext context){
    return MaterialApp(
        routes: <String,WidgetBuilder>{
          '/NewNote': (BuildContext context) => NewNotes(),
          '/Home': (BuildContext context) => HomeScreen()
        },
        title: "Chabarkhi",
        home:  new HomeScreen(),
    );
  }
}

