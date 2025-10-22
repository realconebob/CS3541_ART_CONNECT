import 'dart:io';
import 'dart:nativewrappers/_internal/vm_shared/lib/collection_patch.dart';
import 'package:art_connect/interfaces/image_interface.dart';

class ImageObject implements IImage {
  String _title, _desc, _id;
  List<String> _tags;
  File _file;

  // TODO: Make the constructor

  @override String get getImageTitle => _title;
  @override String get getImageDesc => _desc;
  @override String get getImageId => _id;
  @override List<String> get getImageTags => _tags;
  @override File get getImageFile => _file;

  @override
  Map<String, List<String>> get getImageMetadata => {
    "title": [getImageTitle],
    "description": [getImageDesc],
    "id": [getImageId],
    "tags": getImageTags
  };

}