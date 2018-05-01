import 'package:flutter/material.dart';
import 'note_type_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key key}) : super(key:key);

  @override
  HomeScreenState createState() => new HomeScreenState();

}

class HomeScreenState extends State<HomeScreen> {
  List<String> d = [];

  @override
  void initState() {
    fetchData();
    super.initState();
  }

  fetchData() async{
    TodoProvider todoProvider = new TodoProvider();
    await todoProvider.open();
    var res = await todoProvider.getTodos();
    await todoProvider.close();
    setState((){
      print(res);
      d.clear();
      res.forEach((item) => d.add(item.title));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chabarkhi',style: new TextStyle(color: Colors.black),),
        backgroundColor: Colors.grey[100],
        centerTitle:true,
        primary:true,
        actions: <Widget>[
          IconButton(
          icon: Icon(Icons.replay),
          color: Colors.blueAccent[100],
          onPressed: fetchData,
        )]
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: (){
          Navigator.of(context).pushNamed('/NewNotes');
        },
        backgroundColor: Colors.blueAccent[100],
        child: Icon(Icons.add),
      ),
      body : ListView.builder(
        itemCount: d.length,
        itemBuilder: (BuildContext context,int index){
          return new Container (
            padding: const EdgeInsets.fromLTRB(20.0, 10.0 , 20.0, 10.0),
            color: Colors.red[100],
            child: new Row(children: <Widget>[
              new Text(
                d[index], style: new TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0),
                ),
              ],
            )
          );
        }
      ),
      );
  }
}
