import 'dart:convert';
import 'dart:typed_data'; // Needed for Uint8List
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/models/flutter_filehandler.dart';
import 'package:art_connect/shared.dart';
import 'dart:io';

class ImageObject implements IImage, DBIUploadable {
  static const titleMaxLen  = 1 << 6;
  static const descMaxLen   = 1 << 12;

  String _title, _desc, _id;
  List<String> _tags;
  File? _file;

  // Internal constructor
  ImageObject.internal(this._title, this._desc, this._id, this._tags, this._file);

  // Public constructor
  ImageObject({required String title, required String desc, required String id, required List<String> tags, required File file}):
    this.internal(title, desc, id, tags, file);

  static Future<ImageObject> imageObjectFactory(Map<String, String> data) async {
    String? title, desc, id;
    List<String>? tags;
    String? encoded;

    File? file;

    for(String key in data.keys) {
      switch(key) {
        case "title": title = data[key]; break;
        case "description": desc = data[key]; break;
        case "id": id = data[key]; break;
        case "tags": tags = data[key]?.split(" "); break;
        case "data": encoded = data[key]; break;
        // Ignore unknown keys
      }
    }
    if(!checkNulls([title, desc, id, tags, encoded])) throw InvalidArgumentError("Necessary field left blank in string map");

    // --- FIX: Decode base64 string to bytes and save using writeBytesToTemp ---
    try {
      Uint8List decodedBytes = base64.decode(encoded as String);
      // You must have updated FlutterFilehandler with writeBytesToTemp for this to work
      file = await FlutterFilehandler().writeBytesToTemp(decodedBytes, ".png");
    } catch (e) {
      print("Error decoding image: $e");
      // Handle error or throw
    }
    // -------------------------------------------------------------------------

    return ImageObject.internal(title as String, desc as String, id as String, tags as List<String>, file);
  }

  static Future<List<ImageObject>> imagesFromDB(DBI database, List<String> imageIds, IArtist target) async {
    List<Map<String, String>>? images = await database.getImageDataById(imageIds, target: target);
    if(images == null) throw InvalidArgumentException();
    List<ImageObject> res = <ImageObject>[];

    for(Map<String, String> curImgData in images) {
      res.add(await ImageObject.imageObjectFactory(curImgData));
    }

    return res;
  }

  @override String get getImageTitle => _title;
  @override String get getImageDesc => _desc;
  @override String get getImageId => _id;
  @override List<String> get getImageTags => _tags;
  @override Map<String, List<String>> get getImageMetadata => throw UnimplementedError();
  @override File? get getImageFile => _file;

  @override set setImageMetadata(Map<String, List<String>> newMetadata) {
    throw UnimplementedError();
  } 

  @override set setImageTitle(String newTitle) {
    String tmp = newTitle;
    if(newTitle.length > titleMaxLen) {
      tmp = newTitle.substring(0, titleMaxLen + 1);
    }
    _title = tmp;
  } 

  @override set setImageDesc(String newDesc) {
    String tmp = newDesc;
    if(newDesc.length > descMaxLen) {
      tmp = newDesc.substring(0, descMaxLen + 1);
    }
    _desc = tmp;
  } 

  @override set setImageTags(List<String> newTags) {
    _tags = newTags;
  } 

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

  @override
  Future<Map<String, String>> formatForUpload() async {
    // initialized res map - sahto
    Map<String, String> res = <String, String>{};

    res["title"] = getImageTitle; // added these back to ensure title/desc/id are saved - sahto
    res["description"] = getImageDesc;
    res["id"] = getImageId;

    String tags = "";
    for(String tag in getImageTags) {
        tags += "$tag ";
    }
    tags.trim();
    res["tags"] = tags;

    // --- CRITICAL FIX FOR UPLOAD ---
    // Read the file as BYTES (binary), not as a string (UTF-8)
    // This fixes the "Failed to decode data using encoding 'utf-8'" error
    List<int> fileBytes = await castOrExcept<File>(getImageFile).readAsBytes();
    res["data"] = base64.encode(fileBytes);
    // -------------------------------

    return res;
  }
}