import 'package:flutter_test/flutter_test.dart';

import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/image_object.dart';
import 'dart:io';

/* TODO: I'm not sure what the point of this is. I've kept it in for posterity, but now that we have an actual database api this doesn't seem particularly necessary */

class testingDB implements DBI {
  static final testingDB _instance = testingDB._();
  List<IImage> _localImages;

  testingDB._(): _localImages = [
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

  factory testingDB() {
    return _instance;
  }

  @override
  Map<String, dynamic> getArtistAssocInfo({required String artistId}) {
    throw UnimplementedError();
  }

  @override
  List<IArtist> getBlocked({required String artistId}) {
    throw UnimplementedError();
  }

  @override
  List<IArtist> getFollowing({required String artistId}) {
    throw UnimplementedError();
  }

  @override
  List<IImage> getImages({required String artistId}) {
    return _localImages;
  }

  @override DBI get getInstance => _instance;

  @override
  List<IPost> getPosts({required String artistId}) {
    throw UnimplementedError();
  }

  @override
  List<String> getRandomArtistIds({required int max}) {
    throw UnimplementedError();
  }

}

class DatabaseAccess {
  //we will upgrade this to firebase at some point
  //this currently links to a local file with an array if images
  var db = testingDB();

  String imageId = '';
  File? _imageFile;
  String imageTitle = '';
  String imageDescription = '';
  List<String> imageTags = [];
  List<IImage> imagesToReturn = [];

  //presenter calls this to get the data of a given image
  List<IImage>? search (String? searchedImageId, String? searchedTitle, List<String>? searchedImageTags) {
    imagesToReturn = [];

    //if all parameters are null, we return everything.
    if (searchedImageId == '' && searchedTitle == '' && searchedImageTags == []) {
      imagesToReturn = db.getImages(artistId: "");
    }

    for (IImage image in db.getImages(artistId: "")) {
      //this is our way to "break" if we find a match by any search parameter given
      bool alreadyMatched = false;

      if (searchedImageId != null && alreadyMatched == false) {
        if (image.getImageId == searchedImageId) {
          imagesToReturn.add(image);
          alreadyMatched = true;
        }
      }
      if (searchedTitle != null && alreadyMatched == false) {
        if (image.getImageTitle  == searchedTitle) {
          imagesToReturn.add(image);
          alreadyMatched = true;
        }
      }

      //check if the given image has been matched by a different parameter
      if (searchedImageTags != null && alreadyMatched == false) {

        //check if a previous tag has already matched as well as index < length
        //this should hopefully save some computation for long lists of tags
        for (int i = 0; i < image.getImageTags.length && alreadyMatched == false; i++) {
          if (image.getImageTags[i] == searchedImageTags[i]) {
            imagesToReturn.add(image);
            alreadyMatched = true;
          }
        }
      }
    }

    return imagesToReturn;
  }

}

void main() {
  late testingDB testDB;
  late DatabaseAccess searcher;

  setUp(() {
    testDB = testingDB();
    searcher = DatabaseAccess();
  });

  test('empty parameters should return all images', () {
    print('images to return: ${searcher.imagesToReturn}');
    print(testDB.getImages(artistId: ""));

    searcher.search('', '', []);

    print('images to return: ${searcher.imagesToReturn}');
    expect(searcher.imagesToReturn, testDB.getImages(artistId: ""));
  });
}