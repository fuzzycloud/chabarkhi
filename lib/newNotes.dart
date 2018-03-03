import 'package:flutter/material.dart';
class NewNotes extends StatelessWidget {
  
  void addNewNote(String s){
    print(s);
  }

  void valOnChange(s){
    print(s);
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
