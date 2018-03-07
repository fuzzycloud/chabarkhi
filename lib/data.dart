class DataNotes {

  int id;
  String note;

  static final columns = ["title"];

  DataNotes({this.note,this.id});

  Map toMap(){
    Map map = {
      "title" : note,
      "id": id
    };
    
   return map;
  }
  
  static fromMap(Map map){
    DataNotes dn = new DataNotes();
    dn.note = map["note"];
    dn.id = map["id"];
    return dn;
  }
}
