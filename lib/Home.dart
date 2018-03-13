import 'dart:async';

import 'package:flutter/material.dart';
import 'note_type_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key key}) : super(key:key);

  @override
  HomeScreenState createState() => new HomeScreenState();

}

class HomeScreenState extends State<HomeScreen> {
  List<Todo> todos = [];
  TodoProvider todoProvider ;
  
  HomeScreenState(){
    todoProvider = new TodoProvider();
  }

  @override
  void initState() {
    fetchData();
    super.initState();
  }
  fetchData() async{
    await todoProvider.open();
    var res = await todoProvider.getTodos();
    await todoProvider.close();
    setState((){
      print(res);
      todos.clear();
      todos.addAll(res);
    });
  }

  Future<int> updateTodo (Todo todo) async{
    await todoProvider.open();
    var res = await todoProvider.update(todo);
    await todoProvider.close();
    return res;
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
        itemCount: todos.length,
        itemBuilder: (BuildContext context,int index){
          return new Card(
           child: Column(
            children: <Widget>[
              ListTile(
                title: Text(todos[index].title),
                ),
              Checkbox(value: todos[index].done,onChanged: (bool value) async{
                var item = todos[index];
                item.done = value;
                var res = await updateTodo(item);
                if (res > 0) {
                  setState((){
                    todos[index] = item;
                  });
                }
              },),
            ],
            ),
          );
        }
      ),
    );
  }
}
