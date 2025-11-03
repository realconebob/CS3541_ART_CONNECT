import 'package:art_connect/interfaces/filehandler_interface.dart';
import 'package:art_connect/shared.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

enum _Method {
  tmp, docs;
}

class FlutterFilehandler implements IFileHandler {
  Future<File> _helper(String data, _Method method, [String? filename]) async {
    filename ??= IFileHandler.getRandFileName();

    Directory localDir;
    switch(method) {
      case _Method.tmp: localDir = await getApplicationCacheDirectory(); break;
      case _Method.docs: localDir = await getApplicationDocumentsDirectory();break;
    }

    String path = "${localDir.absolute.path}/$filename";
    File toWrite = File(path).absolute;
    if(toWrite.parent != localDir) throw InvalidArgumentException("caught a path traversal attack. Attempted path: \"${toWrite.path}\"");
    return await toWrite.writeAsString(data);
  }

  @override
  Future<File> writeToTemp(String data, [String? filename]) {
    return _helper(data, _Method.tmp, filename);
  }

  @override
  Future<File> writeToDocs(String data, [String? filename]) {
    return _helper(data, _Method.docs, filename);
  }
}