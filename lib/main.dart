import 'package:flutter/material.dart';
// import 'package:chabarkhi/newNotes.dart';
// import 'package:chabarkhi/MyHome.dart';

List<String> mylist = new List();

void main() {
  runApp(new MaterialApp(
    title: 'Flutter Tutorial',
    home: new Chabarkhi(),
  ));
}

//  _getFirebase async (){
    
//   }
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


class Home extends StatelessWidget {
  deleteData(){
    print('asd');
  }
  @override
  Widget build(BuildContext context) {
    return new Scaffold(
          appBar: new AppBar(
            title: new Text('Chabarkhi')
          ),
          floatingActionButton: new FloatingActionButton(
            onPressed: (){Navigator.of(context).pushNamed('/NewNote');},
            child: new Icon(Icons.add),
          ),
          body : new Container(
              child: new ListView(
                children: <Widget>[
                  new Card(
                    child: new Column(
                      children: <Widget>[
                        new ListTile(
                          onTap: deleteData(),
                          title: const Text('asd'),
                          trailing: new IconButton(onPressed: deleteData(),icon: new Icon(Icons.delete,)),
                          leading: new IconButton(onPressed: deleteData(),icon: new Icon(Icons.delete,)),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            )
          );
      } 
}

class NewNotes extends StatelessWidget {
  String tmp ;
  void addNewNote(String s){
    print(s);
    mylist.add(tmp);
    print(mylist);

    
  }

  void valOnChange(s){
    tmp = s;
  }

   void _showAlert(String value) {
    if(value.isEmpty) return;

    AlertDialog dialog = new AlertDialog(
      content: new Text(value,
      style: new TextStyle(fontSize: 30.0),),
      actions: <Widget>[
        new FlatButton(onPressed: (){}, child: new Text('Yes')),
        new FlatButton(onPressed: (){}, child: new Text('No')),
      ],
    );

    showDialog(child: dialog, context: null);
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
                onPressed: (){
                  addNewNote("Pressed");
                  // Navigator.pop(context);
                  _showAlert('asd');
                  }
              )
            ],
          ),
        ),
      )
    );
  }
}
