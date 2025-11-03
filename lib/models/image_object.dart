import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/models/flutter_filehandler.dart';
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
  factory ImageObject.factory(Map<String, String> data) {
    String? title, desc, id;
    List<String>? tags;
    String? encoded;

    File? file;

    for(String key in data.keys) {
      // Dart is pissing me off by not being sensible over how enums work. As of now, there's no better way of doing this without
      // literally adding features to the language
        // Thanks, Google. Once again, you make a cool langauge and then RUIN it. First Go, now this bs
      switch(key) {
        // DO NOT TOUCH THESE STRINGS OR YOU WILL BREAK THINGS
        case "title": title = data[key]; break;
        case "description": desc = data[key]; break;
        case "id": id = data[key]; break;
        case "tags": tags = data[key]?.split(" "); break;
        case "data": encoded = data[key]; break;
        default: throw InvalidArgumentException("Got unrecognized key in ImageObject.factory(). Got: \"$key\"");
      }
    }
    if(!checkNulls([title, desc, id, tags, encoded])) throw InvalidArgumentException("Necessary field left blank in string map");

    FlutterFilehandler().writeToTemp(filename, data)
  }



  static Future<List<ImageObject>> imagesFromDB(DBI database, List<String> imageIds, IArtist target) async {
    // Guess I'm deciding the implementation of the storage now too
    List<Map<String, String>> images = await database.getImagesById(imageIds, target: target);
    List<ImageObject> res = <ImageObject>[];

    for(Map<String, String> curImgData in images) {
      res.add(ImageObject.factory(curImgData));
    }

    return res;
  }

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