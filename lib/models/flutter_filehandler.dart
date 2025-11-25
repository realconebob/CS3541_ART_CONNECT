import 'package:art_connect/interfaces/filehandler_interface.dart';
import 'package:art_connect/shared.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:typed_data'; // Needed for Uint8List

extension SamePath on Directory {
  bool samePath(Directory o) => o.path == path;
}

enum _Method {
  tmp, docs;
}

class FlutterFilehandler implements IFileHandler {
  // Original helper for Strings
  Future<File> _writeHelper(_Method method, String data, String ext, [String? filename]) async {
    filename ??= IFileHandler.getRandFileName(ext);

    Directory localDir;
    switch(method) {
      case _Method.tmp: localDir = await getApplicationCacheDirectory(); break;
      case _Method.docs: localDir = await getApplicationDocumentsDirectory();break;
    }

    String path = "${localDir.absolute.path}/$filename";
    File toWrite = File(path).absolute;
    if(!toWrite.parent.samePath(localDir)) throw InvalidArgumentException("caught a path traversal attack. Attempted path: \"${toWrite.path}\"");
    return await toWrite.writeAsString(data);
  }

  // --- NEW HELPER FOR BYTES ---
  Future<File> _writeBytesHelper(_Method method, Uint8List data, String ext, [String? filename]) async {
    filename ??= IFileHandler.getRandFileName(ext);

    Directory localDir;
    switch(method) {
      case _Method.tmp: localDir = await getApplicationCacheDirectory(); break;
      case _Method.docs: localDir = await getApplicationDocumentsDirectory();break;
    }

    String path = "${localDir.absolute.path}/$filename";
    File toWrite = File(path).absolute;
    if(!toWrite.parent.samePath(localDir)) throw InvalidArgumentException("caught a path traversal attack. Attempted path: \"${toWrite.path}\"");
    
    // Use writeAsBytes for images!
    return await toWrite.writeAsBytes(data);
  }

  @override
  Future<File> writeToTemp(String data, String ext, [String? filename]) {
    return _writeHelper(_Method.tmp, data, ext, filename);
  }

  @override
  Future<File> writeToDocs(String data, String ext, [String? filename]) {
    return _writeHelper(_Method.docs, data, ext, filename);
  }

  // new implementation for uploading profile photo pls dont touch 
  @override
  Future<File> writeBytesToTemp(Uint8List data, String ext, [String? filename]) {
    return _writeBytesHelper(_Method.tmp, data, ext, filename);
  }

  Future<String> _readHelper(String filename, _Method method) async {
    Directory localDir;
    switch(method) {
      case _Method.tmp: localDir = await getApplicationCacheDirectory(); break;
      case _Method.docs: localDir = await getApplicationDocumentsDirectory();break;
    }

    String path = "${localDir.absolute.path}/$filename";
    File toRead = File(path).absolute;
    if(!toRead.parent.samePath(localDir.absolute)) throw InvalidArgumentException("caught a path traversal attack. Attempted path: \"${toRead.path}\"");
    return await toRead.readAsString();
  }

  @override
  Future<String> readFromTemp(String filename) {
    return _readHelper(filename, _Method.tmp);
  }

  @override
  Future<String> readFromDocs(String filename) {
    return _readHelper(filename, _Method.docs);
  }
}