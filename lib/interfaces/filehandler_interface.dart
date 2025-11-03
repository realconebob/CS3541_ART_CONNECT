import 'dart:io';

abstract interface class IFileHandler {
  Future<File> writeToTemp(String data, [String? filename]);
  Future<File> writeToDocs(String data, [String? filename]);

  static String getRandFileName() {
    return "";
  }
}