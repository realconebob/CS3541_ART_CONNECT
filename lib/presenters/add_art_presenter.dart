import 'dart:io';

import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:uuid/uuid.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:art_connect/models/security.dart';
import 'package:art_connect/shared.dart';
import 'package:art_connect/views/add_artwork_page.dart';
import 'package:image_picker/image_picker.dart';

class AddArtPresenter {
  AddArtPresenter();

  DBI dbi = FlutterFireDBI.getInstance;
  late IArtist user;
  ImagePicker picker = ImagePicker();

  void uploadPost(
    String title,
    String desc,
    String id,
    List<String> tags,
    File? img,
  ) async {
    id = Uuid().v4();
    if (img == null) {
      return;
    }
    
<<<<<<< HEAD
    ImageObject imageToPass = ImageObject(
=======
    var imageToPass = ImageObject(
>>>>>>> datamodel
      title: title,
      desc: desc,
      id: id,
      tags: tags,
      file: img,
    );

    try {
      dbi.uploadImages([
        imageToPass,
      ], target: castOrExcept<IArtist>(Security().getCurrentUser));

      print('Image successfully uploaded');
    } catch (e) {
      print('Error during upload');
    }
  }

  Future<File?> pickImageFromGallery() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final fileToReturn = File(image.path);
      return fileToReturn;
    } else {
      return null;
    }
  }

  Future<List<File?>?>? pickImagesFromGallery() async {
    //for when we rebuild using multiple image selection
    final List<XFile?> images = await picker.pickMultiImage();

    if (images.isNotEmpty) {
      List<File?> filesToReturn = images
          .map((xFile) => File(xFile!.path))
          .toList();

      return filesToReturn;
    } else {
      return null;
    }
  }
}
