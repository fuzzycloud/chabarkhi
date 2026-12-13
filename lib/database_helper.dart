import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static Future<String> getPath() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(path.join(documents.path, 'Chabarkhi'));
    await directory.create(recursive: true);
    // Fail closed: do not open storage if iOS backup exclusion could not be set.
    if (Platform.isIOS) {
      await const MethodChannel('chabarkhi/privacy')
          .invokeMethod<void>('excludeFromBackup');
    }
    return path.join(directory.path, 'notes.db');
  }
}
