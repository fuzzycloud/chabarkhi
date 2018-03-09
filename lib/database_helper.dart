import 'dart:async';
import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static Future<String> getPath() async {
    Directory path = await getApplicationDocumentsDirectory();
    String p = join(path.path, "chabarkhi.db");
    return p;
  }

  static Future deleteChabarkhiDatabase() async {
    var path = await getPath();
    if (await new Directory(dirname(path)).exists()) {
      await deleteDatabase(path);
    } else {
      try {
        await new Directory(dirname(path)).create(recursive: true);
      } catch (e) {
        print(e);
      }
    }
  }
}
