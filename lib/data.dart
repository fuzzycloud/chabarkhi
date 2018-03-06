class DataNotes {
  String note;
  // final int id;
  DataNotes({this.note}){}
  Map toMap(){
    Map map = {
      "note" : note
    };
   return map;
  }
}
