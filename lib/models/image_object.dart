import 'dart:convert';

import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/models/flutter_filehandler.dart';
import 'package:art_connect/shared.dart';
import 'dart:io';

class ImageObject implements IImage {
  static const titleMaxLen = 1 << 6;
  static const descMaxLen = 1 << 12;

  String _title, _desc, _id;
  List<String> _tags;
  File? _file;

  ImageObject.internal(
    this._title,
    this._desc,
    this._id,
    this._tags,
    this._file,
  );
  ImageObject({
    required String title,
    required String desc,
    required String id,
    required List<String> tags,
    required File file,
  }) : this.internal(title, desc, id, tags, file);

  static Future<ImageObject> imageObjectFactory(
    Map<String, String> data,
  ) async {
    String? title, desc, id;
    List<String>? tags;
    String? encoded;

    File? file;

    for (String key in data.keys) {
      switch (key) {
        // DO NOT TOUCH THESE STRINGS OR YOU WILL BREAK THINGS
        case "title":
          title = data[key];
          break;
        case "description":
          desc = data[key];
          break;
        case "id":
          id = data[key];
          break;
        case "tags":
          tags = data[key]?.split(" ");
          break;
        case "data":
          encoded = data[key];
          break;
        default:
          throw InvalidArgumentException(
            "Got unrecognized key in ImageObject.factory(). Got: \"$key\"",
          );
      }
    }
    if (!checkNulls([title, desc, id, tags, encoded]))
      throw InvalidArgumentError("Necessary field left blank in string map");

    // The image data is encoded as a base64 string to get around google's storage thing
    String decoded = utf8.decode(base64.decode(encoded as String));
    file = await FlutterFilehandler().writeToTemp(decoded, ".png");

    return ImageObject.internal(
      title as String,
      desc as String,
      id as String,
      tags as List<String>,
      file,
    );
    
  }
  
  static ImageObject placeholder() {
    return ImageObject.internal(
      "[No Profile Picture]",
      "Default placeholder image",
      "placeholder_${DateTime.now().millisecondsSinceEpoch}",
      ["placeholder", "default"],
      File("assets/images/placeholder.png"),
    );
  }

  

  static Future<List<ImageObject>> imagesFromDB(
    DBI database,
    List<String> imageIds,
    IArtist target,
  ) async {
    // Guess I'm deciding the implementation of the storage now too
    List<Map<String, String>>? images = await database.getImageDataById(
      imageIds,
      target: target,
    );
    if (images == null) throw InvalidArgumentException();
    List<ImageObject> res = <ImageObject>[];

    for (Map<String, String> curImgData in images) {
      res.add(await ImageObject.imageObjectFactory(curImgData));
    }

    return res;
  }

  @override
  String get getImageTitle => _title;
  @override
  String get getImageDesc => _desc;
  @override
  String get getImageId => _id;
  @override
  List<String> get getImageTags => _tags;
  @override
  File? get getImageFile => _file;

  @override
  Map<String, List<String>> get getImageMetadata => {
    "title": [getImageTitle],
    "description": [getImageDesc],
    "id": [getImageId],
    "tags": getImageTags,
  };

  @override
  set setImageTitle(String newTitle) {
    String tmp = newTitle;
    if (newTitle.length > titleMaxLen) {
      tmp = newTitle.substring(0, titleMaxLen + 1);
    }
    _title = tmp;
  } // TODO: Consider constraints

  @override
  set setImageDesc(String newDesc) {
    String tmp = newDesc;
    if (newDesc.length > descMaxLen) {
      tmp = newDesc.substring(0, descMaxLen + 1);
    }
    _desc = tmp;
  } // TODO: Consider constraints

  @override
  set setImageTags(List<String> newTags) {
    _tags = newTags;
  } // TODO: Consider constraints

  @override
  set setImageMetadata(Map<String, List<String>> newMetadata) {
    for (String key in newMetadata.keys) {
      switch (key) {
        case "tags":
          setImageTags = castOrExcept<List<String>>(newMetadata[key]);
        case "title":
          setImageTitle = castOrExcept<List<String>>(newMetadata[key]).first;
        case "description":
          setImageDesc = castOrExcept<List<String>>(newMetadata[key]).first;
      }
    }
  } // TODO: Consider constraints

  @override
  set setImageFile(File imageFile) {
    _file = imageFile;
  }

  @override
  set addImageTags(List<String> tags) {
    _tags.addAll(tags);
  }

  @override
  set delImageTags(List<String> tags) {
    for (String tag in tags) {
      _tags.remove(tag);
    }
  }

  @override
  Future<Map<String, String>> formatForUpload() async {
    String tags = "";
    for (String tag in getImageTags) {
      tags += "$tag ";
    }
    tags.trim();

    String fileContents = await castOrExcept<File>(getImageFile).readAsString();

    return <String, String>{
      "data": base64.encode(utf8.encode(fileContents)),
      "title": getImageTitle,
      "description": getImageDesc,
      "tags": tags
    };
  }
}
