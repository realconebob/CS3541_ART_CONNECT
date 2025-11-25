import 'dart:io';
import 'dart:math';

abstract interface class IFileHandler {
  static const randMax = 999999;

  Future<File> writeToTemp(String data, String ext, [String? filename]);
  Future<File> writeToDocs(String data, String ext, [String? filename]);
  Future<String> readFromTemp(String filename);
  Future<String> readFromDocs(String filename);

  static String getRandFileName(String extension) {
    DateTime now = DateTime.now();
    return "FILE_ArtConnect_${now.year}${now.month}${now.day}_${now.hour}${now.minute}${now.second}${Random().nextInt(randMax)}.$extension";
  }
}
