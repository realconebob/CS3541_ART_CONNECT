import 'dart:io';
import 'package:art_connect/interfaces/image_interface.dart';

class ImageObject implements IImage {
  String _title, _desc, _id;
  List<String> _tags;
  File? _file;

  ImageObject.internal(this._title, this._desc, this._id, this._tags, this._file);
  ImageObject({required String title, required String desc, required String id, required List<String> tags, required File file}):
    this.internal(title, desc, id, tags, file);

  @override String get getImageTitle => _title;
  @override String get getImageDesc => _desc;
  @override String get getImageId => _id;
  @override List<String> get getImageTags => _tags;
  @override File? get getImageFile => _file;

  @override
  Map<String, List<String>> get getImageMetadata => {
    "title": [getImageTitle],
    "description": [getImageDesc],
    "id": [getImageId],
    "tags": getImageTags
  };

}