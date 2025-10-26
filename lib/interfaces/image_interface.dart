import "dart:io";

abstract interface class IImage {
  String get getImageId;
  String get getImageTitle;
  String get getImageDesc;
  List<String> get getImageTags;
  Map<String, List<String>> get getImageMetadata;

  File? get getImageFile;

  // TODO: Consider setters
}