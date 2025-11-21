import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/artist.dart';
import 'package:art_connect/models/security.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:art_connect/shared.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum FFDBICollections {
  artists("artists"),
  images("images"),
  posts("posts");

  final String _path;
  const FFDBICollections(this._path);
  String get getPath => _path;
}

enum FFDBIFields {
  blockedUsers("blocked_users"),
  followedUsers("followed_users"),
  posts("posts"),
  profilePicture("profile_picture"),
  images("images");

  final String _path;
  const FFDBIFields(this._path);
  String get getPath => _path;
}

class FlutterFireDBI implements DBI {
  static final FlutterFireDBI _instance = FlutterFireDBI._();
  final FirebaseFirestore _firebase;
  final Security _secgate;

  FlutterFireDBI._()
      : _firebase = FirebaseFirestore.instance,
        _secgate = Security();

  factory FlutterFireDBI() {
    return _instance;
  }
  
  static DBI get getInstance => _instance;

  @override
  Future<bool> addBlocked(List<IArtist> toBlock, {required IArtist target}) async {
    // if (!_secgate.checkAuth(target)) return false; 
    bool res = false;
    final DocumentReference doc = _firebase.collection(FFDBICollections.artists.getPath).doc(target.getArtistId);
    await _firebase.runTransaction((transaction) async {
      for (IArtist cur in toBlock) {
        transaction.set(doc, {FFDBIFields.blockedUsers.getPath: FieldValue.arrayUnion([cur.getArtistId])}, SetOptions(merge: true));
      }
    }).then((val) => res = true, onError: (e) => print("Error: $e"));
    return res;
  }

  @override
  Future<bool> addFollowing(List<IArtist> toFollow, {required IArtist target}) async {
    // if (!_secgate.checkAuth(target)) return false; 
    bool res = false;
    final DocumentReference doc = _firebase.collection(FFDBICollections.artists.getPath).doc(target.getArtistId);
    await _firebase.runTransaction((transaction) async {
      for (IArtist cur in toFollow) {
        transaction.set(doc, {FFDBIFields.followedUsers.getPath: FieldValue.arrayUnion([cur.getArtistId])}, SetOptions(merge: true));
      }
    }).then((val) => res = true, onError: (e) => print("Error: $e"));
    return res;
  }

  @override
  Future<Map<String, dynamic>?> getArtistAssocInfo({required String artistId}) async {
    Map<String, dynamic>? res;
    await _firebase.collection(FFDBICollections.artists.getPath).doc(artistId).get().then((doc) {
      if (doc.exists && doc.data() != null) res = doc.data() as Map<String, dynamic>;
    }, onError: (e) => res = null);
    return res;
  }

  @override
  Future<List<IArtist>?> getBlocked({required IArtist target}) async {
    List<IArtist> res = [];
    await _firebase.collection(FFDBICollections.artists.getPath).doc(target.getArtistId).get().then((doc) {
       if(!doc.exists) return;
       final data = doc.data() as Map<String, dynamic>;
       List<String> ids = List<String>.from(data[FFDBIFields.blockedUsers.getPath] ?? []);
       for(var id in ids) { /* fetch artist logic */ }
    });
    return res;
  }
  
  @override
  Future<List<IArtist>?> getFollowing({required IArtist target}) async {
      return []; 
  }

  @override
  Future<List<IImage>?> getImages({required IArtist target}) async {
    List<IImage> res = [];
    try {
      final querySnapshot = await _firebase
          .collection(FFDBICollections.images.getPath)
          .where('owners', arrayContains: target.getArtistId)
          .get();

      for (var doc in querySnapshot.docs) {
        final dynamicData = doc.data();
        final stringData = dynamicData.map((key, value) => MapEntry(key, value.toString()));
        res.add(await ImageObject.imageObjectFactory(stringData));
      }
    } catch (e) {
      print("Error getting images: $e");
      return null;
    }
    return res;
  }

  @override
  Future<List<IPost>?> getPosts({required IArtist target}) async {
    return []; 
  }

  @override
  Future<List<String>?> getRandomArtistIds({required int max}) async {
    throw UnimplementedError();
  }

  @override
  Future<bool> modifyAssocData(String key, data, {required IArtist target}) async {
    throw UnimplementedError();
  }

  @override
  Future<bool> removeBlocked(List<IArtist> toUnblock, {required IArtist target}) async {
      return true; 
  }

  @override
  Future<bool> removeFollowing(List<IArtist> toUnfollow, {required IArtist target}) async {
      return true; 
  }

  @override
  Future<bool> removeImages(List<IImage> toRemove, {required IArtist target}) async {
      return true; 
  }

  @override
  Future<bool> removePosts(List<IPost> toRemove, {required IArtist target}) async {
      return true; 
  }

  // --- FIXED UPLOAD IMAGES ---
  @override
  Future<bool> uploadImages(List<IImage> toAdd, {required IArtist target}) async {
    // if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    try {
      for(IImage cur in toAdd) {
        final DocumentReference doc = _firebase
          .collection(FFDBICollections.images.getPath)
          .doc(cur.getImageId);
        
        // 1. Get data
        Map<String, dynamic> data = await (cur as DBIUploadable).formatForUpload();
        
        // 2. Prepare the final map for upload
        // We create a new map to ensure type safety
        Map<String, dynamic> uploadData = Map<String, dynamic>.from(data);
        
        // 3. Add owner using FieldValue.arrayUnion
        uploadData['owners'] = FieldValue.arrayUnion([target.getArtistId]);

        // 4. Use set directly without transaction loop complexity for now to ensure it works
        // (Transactions are good, but let's rule out context issues first)
        await doc.set(uploadData, SetOptions(merge: true));
      }
      res = true;
      print("Successfully uploaded images");
    } catch (e) {
      print("Could not upload images: $e");
      // Rethrow to let the UI see the error
      throw e;
    }

    return res;
  }
  
  @override
  Future<bool> uploadPosts(List<IPost> toAdd, {required IArtist target}) async {
    return false;
  }

  @override
  Future<List<Map<String, String>>?> getImageDataById(List<String> imageIds, {required IArtist target}) async {
    if (imageIds.isEmpty) return [];
    List<Map<String, String>> res = [];
    try {
      final querySnapshot = await _firebase
          .collection(FFDBICollections.images.getPath)
          .where(FieldPath.documentId, whereIn: imageIds)
          .get();

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        res.add(data.map((key, value) => MapEntry(key, value.toString())));
      }
    } catch (e) {
      return null;
    }
    return res;
  }

  @override
  Future<IImage?> getArtistPFP({required String artistId}) async {
    try {
      final artistDoc = await _firebase.collection(FFDBICollections.artists.getPath).doc(artistId).get();
      if (!artistDoc.exists) return null;
      
      String? pfpId = artistDoc.data()?['pfp_id'];
      if (pfpId == null) return null;

      final imgDoc = await _firebase.collection(FFDBICollections.images.getPath).doc(pfpId).get();
      if (!imgDoc.exists) return null;
      
      final data = imgDoc.data()!.map((key, value) => MapEntry(key, value.toString()));
      return await ImageObject.imageObjectFactory(data);
    } catch (e) {
      return null;
    }
  }
}