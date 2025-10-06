import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;

Future<String> loadServiceAccount() async {
  try {
    // For debug/development
    final file = File(
        path.join(Directory.current.path, 'assets', 'service_account.json'));

    if (await file.exists()) {
      return await file.readAsString();
    }

    // For production (when bundled with the app)
    return await rootBundle.loadString('assets/service_account.json');
  } catch (e) {
    throw Exception('Failed to load service account: $e');
  }
}
