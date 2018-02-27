import 'package:flutter/material.dart';
import 'package:chabarkhi/newNotes.dart';
import 'package:chabarkhi/MyHome.dart';


void main() {
  runApp(new MaterialApp(
    title: 'Flutter Tutorial',
    home: new Chabarkhi(),
  ));
}

class Chabarkhi extends  StatelessWidget{
  // List <String> data = new List();
  void youpressedit(String s){
    print(s);
  }
  @override
  Widget build(BuildContext context){
    return new MaterialApp(
        routes: <String,WidgetBuilder>{
          '/NewNote': (BuildContext context) => new NewNotes(),
          '/Home': (BuildContext context) => new Home()
        },
        title: "Chabarkhi",
        home: new Home(),
    );
  }
}