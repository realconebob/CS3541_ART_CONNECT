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


  //presenter calls this to get the data of a given image

  ImageObject? search (String? imageId, String? title, List<String>? imageTags) {

      List queryValues = [imageId, title, imageTags];
      List<String> imageIdsToReturn = [];

          for (ImageObject image in db.localImages) {
             
             if (imageId != null) {
              if (image.imageId == imageId) {
                imageIdsToReturn.add(image.imageId);
                }
              }
              if (title != null) {
             if (image.imageTitle  == title) {
              imageIdsToReturn.add(image.imageId);
             
                }
              }
             
             if (imageTags != null) {
             for (int i = 0; i <= image.imageTags.length; i++) {
              if (image.imageTags[i] == imageTags?[i]) {
                imageIdsToReturn.add(image.imageId);

              }
             }
            }
          }
  }



  



 } 




