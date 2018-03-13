import 'package:flutter/material.dart';
import 'note_type_provider.dart';
import 'Home.dart';
class NewNotes extends StatefulWidget {
  const NewNotes({Key key}) : super(key:key);
  @override
  NewNotesState createState() => new NewNotesState();
}

class NewNotesState extends State<NewNotes> {
  final TextEditingController controller = new TextEditingController();
  Todo todo = new Todo();
  void addNewNote(String s) async {
    TodoProvider todoProvider = new TodoProvider();
    await todoProvider.open();
    Todo x = await todoProvider.insert(todo);
    await todoProvider.close();
    print("Value inserted $x");
    setState(() async {
      todo = new Todo();
      // HomeScreenState home = new HomeScreenState();
      // await home.fetchData();
  });
  }

  void valOnChange(s) {
    setState(() {
      todo.title = s;
      todo.done = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('New note'),
        ),
        body: Container(
          padding: EdgeInsets.all(32.0),
          child: Center(
            child: Column(
              children: <Widget>[
                Text('Enter your text here...'),
                TextField(
                  onChanged: (String value) {
                    valOnChange(value);
                  },
                  decoration:
                      InputDecoration(hintText: "what you wanna do today"),
                      // style: ,
                  controller: controller,
                ),
                RaisedButton(
                    child: Text('Add'),
                    onPressed: () {
                      addNewNote("Pressed");
                      setState(() {});
                      controller.text = "";
                    })
              ],
            ),
          ),
        ));
  }
}
