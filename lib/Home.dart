import 'package:flutter/material.dart';
import 'Database.dart';
import 'Database2.dart';

class HomeScreen extends StatefulWidget {
  @override
  HomeScreenState createState() => new HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  var data;
  List<String> d = ['test1','test2','test3'];
  fetchData() async{
      Todo td = new Todo();
      TodoProvider tp = new TodoProvider() ;
      td = await tp.getTodo(0);
      print('$td');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chabarkhi'),
        centerTitle:true, 
        primary:true,
        actions: <Widget>[
          IconButton(
          icon: Icon(Icons.replay),
          onPressed: fetchData,
        )]
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: (){
          Navigator.of(context).pushNamed('/NewNotes');
        },
        child: Icon(Icons.add),
      ),
      body : ListView.builder(
        itemCount: d.length,
        itemBuilder: (BuildContext context,int index){
          return new Card(
            color: Colors.red,
            child: Row(children: <Widget>[
              Text(
                d[index]
                ),
            ],)
          );
        }
      ),
      );
  }
}
