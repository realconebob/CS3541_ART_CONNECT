import 'package:art_connect/interfaces/image_interface.dart';

class LocalDatabaseForTesting {
  static final LocalDatabaseForTesting _instance = LocalDatabaseForTesting._();
  List<IImage> _localImages;

  LocalDatabaseForTesting._(): _localImages = [
    IImage(
      "0", null, "Misty Morning",
      "It all fades to grey..",
      ["watercolor", "impressionist"]
    ),
    IImage(
      "1", null, "Midnight",
      "You can't see me",
      ["anime", "experimental"]
    ),
    IImage(
      "2", null, "White",
      "Flashbang",
      ["boring", "sellout"]
    ),
  ];

  factory LocalDatabaseForTesting() {
    return _instance;
  }

  List<IImage> get getImages => _localImages;
}