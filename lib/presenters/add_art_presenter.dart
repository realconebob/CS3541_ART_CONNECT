import 'dart:io';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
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

  Future<void> uploadPost(
    String title,
    String desc,
    String id,
    List<String> tags,
    File? img,
    String ownerId, 
  ) async {
    String imageId = const Uuid().v4(); 
    String postId = const Uuid().v4();
    
    if (img == null) return;
    
    var imageToPass = ImageObject(
      title: title,
      desc: desc,
      id: imageId, 
      tags: tags,
      file: img,
    );

    try {
      IArtist targetArtist = _SimpleArtist(ownerId);

      bool success = await dbi.uploadImages([
        imageToPass,
      ], target: targetArtist);

      if (!success) {
        throw Exception("Image upload failed");
      }
      final postRef = FirebaseFirestore.instance.collection('posts').doc(postId);
      
      final Map<String, dynamic> postData = {
        'postId': postId,
        'ownerId': ownerId,
        'postType': 'Artwork',
        'title': title,
        'description': desc,
        'imageId': imageId, // Link to the image doc
        'createdAt': FieldValue.serverTimestamp(),
        'likes': 0,
        'tags': tags,
      };

      await postRef.set(postData);

      print('Artwork post successfully created');
    } catch (e) {
      print('Error during upload: $e');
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