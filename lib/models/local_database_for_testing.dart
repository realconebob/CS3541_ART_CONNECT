import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/models/image_object.dart';
import 'dart:io';

class LocalDatabaseForTesting {
  static final LocalDatabaseForTesting _instance = LocalDatabaseForTesting._();
  List<IImage> _localImages;

  LocalDatabaseForTesting._(): _localImages = [
    ImageObject(
      title: "Misty Morning",
      desc: "It all fades to grey..",
      id: "0",
      tags: ["watercolor", "impressionist"],
      file: Object() as File
    ),

    ImageObject(
      title: "Midnight",
      desc: "You can't see me",
      id: "1",
      tags: ["anime", "experimental"],
      file: Object() as File
    ),

    ImageObject(
      title: "White",
      desc: "Flashbang",
      id: "2",
      tags: ["boring", "sellout"],
      file: Object() as File
    ),
  ];

  factory LocalDatabaseForTesting() {
    return _instance;
  }

  List<IImage> get getImages => _localImages;
}