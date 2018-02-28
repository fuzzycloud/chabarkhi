import 'package:flutter/material.dart';

class Home extends StatelessWidget {
   deleteData(String s){
    print(s);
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
                          title: const Text('asd'),
                          trailing: new RaisedButton (onPressed: null,child: const Icon(Icons.delete),),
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