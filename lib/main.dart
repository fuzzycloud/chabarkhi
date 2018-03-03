import 'package:flutter/material.dart';
import 'package:chabarkhi/newNotes.dart';
import 'package:chabarkhi/MyHome.dart';

List<String> mylist = List();

void main() {
  runApp( MaterialApp(
    title: 'Flutter Tutorial',
    home:  Chabarkhi(),
  ));
}


class Chabarkhi extends  StatelessWidget{
  void youpressedit(String s){
    print(s);
  }
  @override
  Widget build(BuildContext context){
    return MaterialApp(
        routes: <String,WidgetBuilder>{
          '/NewNote': (BuildContext context) => NewNotes(),
          '/Home': (BuildContext context) => Home()
        },
        title: "Chabarkhi",
        home: Home(),
    );
  }
}

