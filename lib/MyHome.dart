import 'package:flutter/material.dart';

class Home extends StatelessWidget {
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
                shrinkWrap: true,
                padding: const EdgeInsets.all(20.0),
                children: <Widget>[
                  const Text('I\'m dedicating every day to you'),
                  const Text('Domestic life was never quite my style'),
                  const Text('When you smile, you knock me out, I fall apart'),
                  const Text('And I thought I was so smasdart'),
                ],
              )
            )
          );
      } 
}