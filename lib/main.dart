import 'package:flutter/material.dart';
// import 'package:chabarkhi/newNotes.dart';
// import 'package:chabarkhi/MyHome.dart';

List<String> mylist = List();

void main() {
  runApp( MaterialApp(
    title: 'Flutter Tutorial',
    home:  Chabarkhi(),
  ));
}

//  _getFirebase async (){
    
//   }
class Chabarkhi extends  StatelessWidget{
  // List <String> data = List();
 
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


class Home extends StatelessWidget {
  deleteData(){
    print('asd');
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
          appBar: AppBar(
            title: Text('Chabarkhi')
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: (){Navigator.of(context).pushNamed('/NewNote');},
            child: Icon(Icons.add),
          ),
          body : Container(
              child: ListView(
                children: <Widget>[
                  Card(
                    child: Column(
                      children: <Widget>[
                        ListTile(
                          onTap: deleteData(),
                          title: const Text('asd'),
                          trailing: IconButton(onPressed: deleteData(),icon: Icon(Icons.delete,)),
                          leading: IconButton(onPressed: deleteData(),icon: Icon(Icons.delete,)),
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

    AlertDialog dialog = AlertDialog(
      content: Text(value,
      style: TextStyle(fontSize: 30.0),),
      actions: <Widget>[
        FlatButton(onPressed: (){}, child: Text('Yes')),
        FlatButton(onPressed: (){}, child: Text('No')),
      ],
    );

    showDialog(child: dialog, context: null);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('note'),),
      body: Container(
        padding: EdgeInsets.all(32.0),
        child: Center(
          child: Column(
            children: <Widget>[
              Text('Enter your text here'),
              TextField(
                onChanged: (String value){valOnChange(value);},
                ),
              RaisedButton(
                child:  Text('Add'),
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
