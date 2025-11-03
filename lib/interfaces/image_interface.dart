import "dart:io";

abstract interface class IImage {
  String get getImageId;
  String get getImageTitle;
  String get getImageDesc;
  List<String> get getImageTags;
  Map<String, List<String>> get getImageMetadata;
  File? get getImageFile;

  set setImageTitle(String newTitle);
  set setImageDesc(String newDesc);
  set setImageTags(List<String> newTags);
  set setImageMetadata(Map<String, List<String>> newMetadata);
  set setImageFile(File imageFile);
}
