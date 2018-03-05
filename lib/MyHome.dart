import 'package:flutter/material.dart';
import 'Database.dart';
class Home extends StatelessWidget {
   deleteData(String s){
    print(s);
  }
  void anotherfunction () async{
    DatabaseClient dc = new DatabaseClient();
    print('you called me ');
    await dc.create();
  }
  @override
  Widget build(BuildContext context) {
    anotherfunction();
    return Scaffold(
          appBar: AppBar(
            title: Text('Chabarkhi')
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: (){Navigator.of(context).pushNamed('/NewNote');},
            child: Icon(Icons.add),
          ),
          body : Container(
            height: 56.3,
            // padding: EdgeInsetsGeometry(12.0),
              child: ListView(
                children: <Widget>[
                  Card(
                    child: Column(
                      children: <Widget>[
                      ListTile(
                          title: const Text('aasdsd'),
                          trailing: RaisedButton (onPressed: null,child: const Icon(Icons.delete),),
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