import 'package:flutter/material.dart';
import 'package:chabarkhi/Home.dart';
import 'new_note.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  // DatabaseClient dc = new DatabaseClient();
  runApp( new Chabarkhi());
}

class Chabarkhi extends  StatelessWidget{
  Chabarkhi() {
    print("Chabarkhi constructor called");
  }
  @override
  Widget build(BuildContext context){
    return MaterialApp(
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: [
        const Locale('en', 'US'), // English
        // const Locale('he', 'IL'), // Hebrew
      
      ],
      routes: <String,WidgetBuilder>{
        '/NewNotes': (BuildContext context) => NewNotes(),
        '/Home': (BuildContext context) => HomeScreen()
      },
      title: "Chabarkhi",
      home:  new HomeScreen(),
    );
  }
}

