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
