import 'dart:async';
import 'package:flutter/material.dart';
import 'note_type_provider.dart';
// import 'package:admob/admob.dart';
// import 'package:firebase_analytics/firebase_analytics.dart';
// import 'package:flutter/services.dart';
// import 'package:usage/usage_io.dart';

// final analytics = new FirebaseAnalytics();
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key key}) : super(key:key);

  @override
  HomeScreenState createState() => new HomeScreenState();

}

class HomeScreenState extends State<HomeScreen> {
  // Analytics ga = new AnalyticsIO('myid', 'applicationName', 'applicationVersion')
  // documentsDirectory: PathProvider.getApplicationDocumentsDirectory());
  
  
  List<Todo> todos = [];
  TodoProvider todoProvider ;
  String _loadInterstitialResponse;

  String _showInterstitialResponse;
  HomeScreenState(){
    todoProvider = new TodoProvider();
  }

  @override
  void initState() {
    fetchData();
    super.initState();
    // loadInterstitialAd();
  }
  // loadInterstitialAd() async {
  //   String loadResponse;
  //   String APP_ID = "ca-app-pub-3113079575097435~2607033344";
  //   String AD_UNIT_ID = "ca-app-pub-3113079575097435/2691202945";
  //   bool TESTING =true;
  // String DEVICE_ID = "Only necessary for testing: The device id you are testing with";
  //   try {
  //     loadResponse = await Admob.loadInterstitial(APP_ID, AD_UNIT_ID, DEVICE_ID, TESTING);
  //   } on Exception {
  //     print("false");
  //   }
  //   setState(() {
  //     _loadInterstitialResponse = loadResponse;
  //   });
  // }
  // showInterstitialAd() async {
  //   String showResponse;
  //   try {
  //     showResponse = await Admob.showInterstitial;
  //   } on Exception {
  //     // showResponse = false;
  //     print("false");
  //   }
  //   setState(() {
  //     _showInterstitialResponse = showResponse;
  //   });
  // }

  fetchData() async{
    await todoProvider.open();
    var res = await todoProvider.getTodos();
    await todoProvider.close();
    setState((){
      print(res);
      todos.clear();
      todos.addAll(res);
    });
    // showInterstitialAd(); 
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
                leading: Checkbox(value: todos[index].done,onChanged: (bool value) async{
                    var item = todos[index];
                    item.done = value;
                    var res = await updateTodo(item);
                    if (res > 0) {
                      setState((){
                        todos[index] = item;
                      });
                    }
                  },
                ),
              ),
            ],
            ),
          );
        }
      ),
    );
  }
}
