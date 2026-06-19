import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<void> downloadCsv(String fileName, String content) async {
  final directory = await getApplicationDocumentsDirectory();
  final path = '${directory.path}/$fileName';
  final file = File(path);
  await file.writeAsString(content);
}
