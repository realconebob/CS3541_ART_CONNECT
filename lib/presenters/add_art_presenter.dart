import 'dart:convert';
import 'dart:io';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Helper class to satisfy IArtist interface for uploads
class _SimpleArtist implements IArtist, DBIUploadable {
  final String _id;
  _SimpleArtist(this._id);
  @override String get getArtistId => _id;
  @override String get getUsername => "";
  @override String get getBiography => "";
  @override IImage get getProfilePicture => throw UnimplementedError();
  @override set setUsername(String newUname) {}
  @override set setBiography(String newBio) {}
  @override set setProfilePicture(IImage newImage) {}

  @override
  Future<Map<String, String>> formatForUpload() async {
    return {}; 
  }
}

class AddArtPresenter {
  AddArtPresenter();

  DBI dbi = FlutterFireDBI.getInstance;
  ImagePicker picker = ImagePicker();

// 4. Implement the Post function
  Future<void> postArtwork(File imageFile, String title, String description, String tags,) async {
      
    try {
      
      // 1. Get the current user ID
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("No user logged in");
      }
      final String userId = user.uid;

    var bytes = await imageFile.readAsBytes();
      final String imageAsbase64 = base64Encode(bytes as List<int>);
      // 2. Create a new document in the 'images' collection
      final postRef = FirebaseFirestore.instance.collection('images').doc();
      

      // 3. Create the data map
      final Map<String, dynamic> imageData = {
        'data': imageAsbase64,
        'id': postRef.id,
        'owners': [userId],
        'title': title,
        'description': description,
        'tags': tags.split(',').map((e) => e.trim()).toList(),
      };

      await postRef.set(imageData);

    } catch (e) {
      rethrow;
    }
  }
  

  Future<File?> pickImageFromGallery() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 25);

    if (image != null) {
      final fileToReturn = File(image.path);
      return fileToReturn;
    } else {
      return null;
    }
  }

  Future<List<File?>?>? pickImagesFromGallery() async {
    final List<XFile?> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      return images.map((xFile) => File(xFile!.path)).toList();
    } else {
      return null;
    }
  }
}