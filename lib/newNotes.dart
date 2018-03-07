import 'package:flutter/material.dart';
import 'Database.dart';
import 'data.dart';
/**
 * File name should be same as class name
 * Follow naming convention
 * Also write comments above class  that what that class it doing
 */
class NewNotes extends StatefulWidget{
  @override
  NewNotesState createState() => new NewNotesState();
}
class NewNotesState extends State<NewNotes> {

  final TextEditingController controller = new TextEditingController();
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
                decoration: InputDecoration(
                  hintText: "what you wanna do today"
                ),
                controller: controller,
                ),
              RaisedButton(
                child:  Text('Add'),
                onPressed: (){
                  addNewNote("Pressed");
                  setState((){

                  });
                  controller.text = "";
                }
              )
            ],
          ),
        ),
      )
    );
  }
}
