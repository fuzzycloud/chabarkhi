import 'package:flutter/material.dart';
import 'package:chabarkhi/NewNotes.dart';
import 'package:chabarkhi/Home.dart';
import 'Database.dart';

void main() {
  // DatabaseClient dc = new DatabaseClient();
  runApp( new Chabarkhi());
}

class Chabarkhi extends  StatelessWidget{

  void youpressedit(String s){
    print(s);
  }
  @override
  Widget build(BuildContext context){
    return MaterialApp(
        routes: <String,WidgetBuilder>{
          '/NewNotes': (BuildContext context) => NewNotes(),
          '/Home': (BuildContext context) => HomeScreen()
        },
        title: "Chabarkhi",
        home:  new HomeScreen(),
    );
  }
}

