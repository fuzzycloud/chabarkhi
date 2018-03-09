import 'package:flutter/material.dart';
import 'Database.dart';
import 'Database2.dart';
import 'Data.dart';

class NewNotes extends StatefulWidget{
  @override
  NewNotesState createState() => new NewNotesState();
}
class NewNotesState extends State<NewNotes> {

  final TextEditingController controller = new TextEditingController();
  DataNotes dn = new DataNotes();
  String s1;
  void addNewNote(String s) async{
    // print(s);
    // DatabaseClient dc = new DatabaseClient();
    // DataNotes dn = new DataNotes();
    // dn.note = s;
    Todo todo = new Todo();
    TodoProvider todoProvider = new TodoProvider();
    String path = await initDeleteDb("chabarkhi.db");
    todo.title = s1;
    todo.done = false;
    print(' s = $s');
    print(todo.toMap());
    await todoProvider.open(path);  
    Todo x = await todoProvider.insert(todo);
    print("Value inserted $todo with id = $x");
    print(todo.id);
  }

  void valOnChange(s){
    setState( () {
    print(s);
    s1 = s;
    dn.note = s;

    });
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
                decoration: InputDecoration(
                  hintText: "what you wanna do today"
                ),
                controller: controller,
                ),
              RaisedButton(
                child:  Text('Add'),
                onPressed: (){
                  addNewNote("Pressed");
                  setState((){

                  });
                  controller.text = "";
                }
              )
            ],
          ),
        ),
      )
    );
  }
}
