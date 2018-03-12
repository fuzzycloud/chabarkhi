import 'package:flutter/material.dart';
import 'note_type_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key key}) : super(key:key);

  @override
  HomeScreenState createState() => new HomeScreenState();

}

class HomeScreenState extends State<HomeScreen> {
  List<String> d = [];
  List<bool> done = [];
  void youcallme(s){
    print("hey $s");
  }
  @override
  void initState() {
    fetchData();
    super.initState();
  }
  checkboxChange(int i,bool v){
    print("Checkbox $done[$i]");
    this.setState( (){
      done[i] = v;
      print(done);
    });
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
      res.forEach((item) => done.add(item.done));
    });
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
           child: Container(
             child: CheckboxListTile(
               value: done[index],
               onChanged:  checkboxChange(index,true),
               title: Text(d[index]),
             ),
            //  child: ListTile(
            //    title: Text(d[index]),
               
            //    trailing:IconButton(onPressed:(){ youcallme(index); },icon: Icon(Icons.delete),),
            //    leading: Checkbox(onChanged:checkboxChange(index), value: done[index] ),
            //  ),
            ),
          );
        }
      ),
    );
  }
}
