import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/shared.dart';
import 'dart:io';

class ImageObject implements IImage {
  static const TITLE_MAX_LEN = 1 << 6;
  static const DESC_MAX_LEN = 1 << 12;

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

  @override set setImageTitle(String newTitle) {
    String tmp = newTitle;
    if(newTitle.length > TITLE_MAX_LEN) {
      tmp = newTitle.substring(0, TITLE_MAX_LEN + 1);
    }
    _title = tmp;
  } // TODO: Consider constraints

  @override set setImageDesc(String newDesc) {
    String tmp = newDesc;
    if(newDesc.length > DESC_MAX_LEN) {
      tmp = newDesc.substring(0, DESC_MAX_LEN + 1);
    }
    _desc = tmp;
  } // TODO: Consider constraints

  @override set setImageTags(List<String> newTags) {_tags = newTags;} // TODO: Consider constraints

  @override set setImageMetadata(Map<String, List<String>> newMetadata) {
    for(String key in newMetadata.keys) {
      switch(key) {
        case "tags": setImageTags = castOrExcept<List<String>>(newMetadata[key]);
        case "title": setImageTitle = castOrExcept<List<String>>(newMetadata[key]).first;
        case "description": setImageDesc = castOrExcept<List<String>>(newMetadata[key]).first;
      }
    }

  } // TODO: Consider constraints

  @override set setImageFile(File imageFile) {_file = imageFile;}

  @override
  set addImageTags(List<String> tags) {
    _tags.addAll(tags);
  }

  @override
  set delImageTags(List<String> tags) {
    for(String tag in tags) {
      _tags.remove(tag);
    }
  }
}