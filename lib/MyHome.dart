import 'package:flutter/material.dart';
import 'Database.dart';
/**
 * Remove unsued commented code
 */
class HomeScreen extends StatefulWidget {
  @override
  HomeScreenState createState() => new HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  var data;
  List<String> d = ['hey','asd','test3'];
  // d.add('asdzx');
  fetchData() async{
    print('why you click me ?');
    this.setState((){
      DatabaseClient db = new DatabaseClient(); 
      this.data = db.fetchDataRaw();
    });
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
        onPressed: (){
          Navigator.of(context).pushNamed('/NewNote');
        },
        child: Icon(Icons.add),
      ),
      body : Container(
        height: 56.3,
        // padding: EdgeInsetsGeometry(12.0),
        
          child: ListView.builder(
            itemBuilder: (BuildContext context,int index){
              return new Card(
                  child: new Text(d[index] + "index is $index"),
              );
            },
            // children: <Widget>[
            //   Card(
            //     child: Column(
            //       children: <Widget>[
            //       ListTile(
            //           title: const Text('aasdsd'),
            //           trailing: RaisedButton (onPressed: null,child: const Icon(Icons.delete),),
            //         ),
            //       ],
            //     ),
            //   ),
            // ],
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