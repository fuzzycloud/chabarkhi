import 'package:flutter/material.dart';
import 'Database.dart';
import 'data.dart';
class NewNotes extends StatelessWidget {
  DataNotes dn = new DataNotes();
  String s1;
  void addNewNote(String s) async{
    print(s);
    DatabaseClient dc = new DatabaseClient();
    await dc.create();
    await dc.insertData(s1);
  }

  void valOnChange(s){
    print(s);
    s1 = s;
    dn.note = s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('New note'),),
      body: Container(
        padding: EdgeInsets.all(32.0),
        child: Center(
          child: Column(
            children: <Widget>[
              Text('Enter your text here...'),
              TextField(
                onChanged: (String value){valOnChange(value);},
                ),
              RaisedButton(
                child:  Text('Add'),
                onPressed: (){addNewNote("Pressed");}
              )
            ],
          ),
        ),
      )
    );
  }
}
