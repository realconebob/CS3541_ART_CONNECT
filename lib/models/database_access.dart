 import 'dart:io';
import 'package:art_connect/models/image_object.dart';
import 'local_database_for_testing.dart';

class DatabaseAccess {

  //we will upgrade this to firebase at some point
  //this currently links to a local file with an array if images
  var db = LocalDatabaseForTesting();


  String imageId = '';
  File? _imageFile;
  String imageTitle = '';
  String imageDescription = '';
  List<String> imageTags = [];
  List<ImageObject> imagesToReturn = [];


  //presenter calls this to get the data of a given image

  List<ImageObject>? search (String? searchedImageId, String? searchedTitle, List<String>? searchedImageTags) {

      
      imagesToReturn = [];

      //if all parameters are null, we return everything.
      if (searchedImageId == '' && searchedTitle == '' && searchedImageTags == []) {
        imagesToReturn = db.localImages;
      }

          for (ImageObject image in db.localImages) {
             
             //this is our way to "break" if we find a match by any search parameter given
              bool alreadyMatched = false;




             if (searchedImageId != null && alreadyMatched == false) {
              if (image.imageId == searchedImageId) {
                imagesToReturn.add(image);
                alreadyMatched = true;
                }
              }
              if (searchedTitle != null && alreadyMatched == false) {
             if (image.imageTitle  == searchedTitle) {
              imagesToReturn.add(image);
              alreadyMatched = true;
             
                }
              }
             
             //check if the given image has been matched by a different parameter
             if (searchedImageTags != null && alreadyMatched == false) {

              //check if a previous tag has already matched as well as index < length
              //this should hopefully save some computation for long lists of tags
             for (int i = 0; i < image.imageTags.length && alreadyMatched == false; i++) {
              if (image.imageTags[i] == searchedImageTags?[i]) {
                imagesToReturn.add(image);
                alreadyMatched = true;
                

              }
             }
            }

          }
          return imagesToReturn;
  }
 } 




