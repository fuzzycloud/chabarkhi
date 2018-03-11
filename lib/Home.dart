import 'package:flutter/material.dart';
import 'note_type_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key key}) : super(key:key);

  @override
  HomeScreenState createState() => new HomeScreenState();

}

class HomeScreenState extends State<HomeScreen> {
//   Future<T> showMenu<T>({
//   BuildContext context,
//   RelativeRect position,
//   @required List<PopupMenuEntry<T>> items,
//   T initialValue,
//   double elevation: 8.0,
// }) {
//   assert(context != null);
//   assert(items != null && items.isNotEmpty);
//   return Navigator.push(context, new _PopupMenuRoute<T>(
//     position: position,
//     items: items,
//     initialValue: initialValue,
//     elevation: elevation,
//     theme: Theme.of(context, shadowThemeOnly: true),
//     barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
//   ));
// }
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
      body : ListView(
        // itemCount: d.length,
        // tra
        // itemBuilder: (BuildContext context,int index){
        //   return new Card(
        //     color: Colors.red,
        //     child: Row(children: <Widget>[
        //       Text(
        //         d[index]
        //         ),
        //     ],
        //     )
        //   );
        // }
        children: <Widget>[
          ListTile(
            title: Text("Something"),
            trailing: PopupMenuButton(
              itemBuilder: (BuildContext context) => <PopupMenuItem<String>>[
                new PopupMenuItem<String>(
                  value: "Hey",
                  child: const Text('Context menu item one')
                ),
                const PopupMenuItem<String>(
                  enabled: false,
                  child: const Text('A disabled menu item')
                ),
                new PopupMenuItem<String>(
                  value: "Hello",
                  child: const Text('Context menu item three')
                ),
              ]
            ),
            )
        ],
      ),
      );
  }
}
