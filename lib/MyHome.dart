import 'package:flutter/material.dart';

class Home extends StatelessWidget {
   deleteData(String s){
    print(s);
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