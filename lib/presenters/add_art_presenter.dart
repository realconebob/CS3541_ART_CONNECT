import 'dart:io';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart'; // Needed for helper class
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:uuid/uuid.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore directly for post creation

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
    // 1. Generate IDs
    String imageId = const Uuid().v4(); 
    String postId = const Uuid().v4();
    
    if (img == null) return;
    
    // 2. Create Image Object
    // ImageObject implements DBIUploadable, so this satisfies the interface check
    var imageToPass = ImageObject(
      title: title,
      desc: desc,
      id: imageId, 
      tags: tags,
      file: img,
    );

    try {
      IArtist targetArtist = _SimpleArtist(ownerId);

      // 3. Upload Image to 'images' collection
      // imageToPass is cast to DBIUploadable inside uploadImages if necessary, which works because ImageObject implements it.
      bool success = await dbi.uploadImages([
        imageToPass,
      ], target: targetArtist);

      if (!success) {
        throw Exception("Image upload failed");
      }

      // 4. Create Post in 'posts' collection
      // This links the post to the image we just uploaded
      final postRef = FirebaseFirestore.instance.collection('posts').doc(postId);
      
      final Map<String, dynamic> postData = {
        'postId': postId,
        'ownerId': ownerId,
        'postType': 'Artwork', // Important!
        'title': title,
        'description': desc,
        'imageId': imageId, // Link to the image document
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
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    return image != null ? File(image.path) : null;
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