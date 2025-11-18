import "package:art_connect/interfaces/database_interface.dart";
import "dart:io";

abstract interface class IImage implements DBIUploadable {
  String get getImageId;
  String get getImageTitle;
  String get getImageDesc;
  List<String> get getImageTags;
  Map<String, List<String>> get getImageMetadata;
  File? get getImageFile;

  set setImageTitle(String title);
  set setImageDesc(String desc);
  set setImageTags(List<String> tags);
  set addImageTags(List<String> tags);
  set delImageTags(List<String> tags);
  set setImageMetadata(Map<String, List<String>> metadata);
  set setImageFile(File imageFile);
}
