import 'package:flutter/material.dart';
// import 'package:chabarkhi/Database.dart';
import 'Database.dart';
// import 'Database.dart';



class HomeScreen extends StatefulWidget {
  @override
  HomeScreenState createState() => new HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  fetchData() async{
    print('why you click me ?');
    DatabaseClient db = new DatabaseClient();
    List<Map> list = await db.fetchDataRaw();
    print(list);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chabarkhi'),
        centerTitle:true, 
        primary:true,
        // flexibleSpace: IconButton(icon: Icons.replay,)
        actions: <Widget>[
          IconButton(
          icon: Icon(Icons.replay),
          onPressed: fetchData,
        )]
        // leading: Text('asd'),
        // automaticallyImplyLeading: tr\,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: (){Navigator.of(context).pushNamed('/NewNote');},
        child: Icon(Icons.add),
      ),
      body : Container(
        height: 56.3,
        // padding: EdgeInsetsGeometry(12.0),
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
// class Home extends StatelessWidget {
//    deleteData(String s){
//     print(s);
//   }
//   void anotherfunction () async{
//     DatabaseClient dc = new DatabaseClient();
//     print('you called me ');
//     await dc.create();
//   }
//   @override
//   Widget build(BuildContext context) {
//     anotherfunction();
//     return Scaffold(
//           appBar: AppBar(
//             title: Text('Chabarkhi'),
//             centerTitle:true, 
//             primary:true,
//             // flexibleSpace: IconButton(icon: Icons.replay,)
//             actions: <Widget>[
//              IconButton(
//               icon: Icon(Icons.replay),
//               tooltip: 'Air it',
//               onPressed: null,
//             )]
//             // leading: Text('asd'),
//             // automaticallyImplyLeading: tr\,
//           ),
//           floatingActionButton: FloatingActionButton(
//             onPressed: (){Navigator.of(context).pushNamed('/NewNote');},
//             child: Icon(Icons.add),
//           ),
//           body : Container(
//             height: 56.3,
//             // padding: EdgeInsetsGeometry(12.0),
//               child: ListView(
//                 children: <Widget>[
//                   Card(
//                     child: Column(
//                       children: <Widget>[
//                       ListTile(
//                           title: const Text('aasdsd'),
//                           trailing: RaisedButton (onPressed: null,child: const Icon(Icons.delete),),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               )
//             )
//           );
//       } 
// }