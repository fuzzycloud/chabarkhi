import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  // Keep the original location so existing notes survive the upgrade.
  static Future<String> getPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return path.join(directory.path, 'chabarkhi.db');
  }

  static Future<void> deleteChabarkhiDatabase() async {
    await deleteDatabase(await getPath());
  }
}
