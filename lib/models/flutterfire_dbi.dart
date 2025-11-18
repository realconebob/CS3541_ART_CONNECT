import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/artist.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:art_connect/models/security.dart';
import 'package:art_connect/shared.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

// ... (comments at top) ...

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

  // ... (addBlocked function is fine) ...
  @override
  Future<bool> addBlocked(List<IArtist> toBlock, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;
    bool res = false;

    final DocumentReference doc = _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId);

    await _firebase.runTransaction((transaction) async {
      for (IArtist cur in toBlock) {
        transaction.set(
            doc,
            {
              FFDBIFields.blockedUsers.getPath:
                  FieldValue.arrayUnion([cur.getArtistId])
            },
            SetOptions(merge: true));
      }

      return;
    }).then((val) {
      res = true;
      print("Successfully blocked specified users");
    }, onError: (e) => print("Could not block users: $e"));

    return res;
  }


  // ... (addFollowing function is fine) ...
  @override
  Future<bool> addFollowing(List<IArtist> toFollow, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;
    bool res = false;

    final DocumentReference doc = _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId);

    await _firebase.runTransaction((transaction) async {
      for (IArtist cur in toFollow) {
        transaction.set(
            doc,
            {
              FFDBIFields.followedUsers.getPath:
                  FieldValue.arrayUnion([cur.getArtistId])
            },
            SetOptions(merge: true));
      }

      return;
    }).then((val) {
      res = true;
      print("Successfully followed specified users");
    }, onError: (e) => print("Could not block users: $e"));

    return res;
  }


  @override
  Future<Map<String, dynamic>?> getArtistAssocInfo(
      {required String artistId}) async {
    Map<String, dynamic>? res;

    await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(artistId)
        .get()
        .then((DocumentSnapshot doc) {
      
      // --- THIS IS THE FIX ---
      // Check if the document exists before trying to read data
      if (doc.exists && doc.data() != null) {
        res = doc.data() as Map<String, dynamic>;
      } else {
        // If doc doesn't exist (new user), return null safely
        res = null; 
      }
      // ---------------------

    }, onError: (e) {
      print("Could not get artist info: $e");
      res = null; // Also return null on error
    });

    return res;
  }

  @override
  Future<List<IArtist>?> getBlocked({required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return null;
    List<IArtist>? res = [];
    List<String> artistIds = [];

    await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId)
        .get()
        .then((doc) {
      if (!doc.exists) return; // Add safety check
      final data = doc.data() as Map<String, dynamic>;
      // Cast to List<String> to be safe
      artistIds = List<String>.from(data[FFDBIFields.blockedUsers.getPath] ?? []);
    }, onError: (e) => print("Could not get blocked users: $e"));

    for (String curId in artistIds) {
      res.add(await Artist.artistFromDB(this, curId));
    }

    return res;
  }

  @override
  Future<List<IArtist>?> getFollowing({required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return null;

    List<IArtist> res = [];
    List<String> artistIds = []; // <-- FIX: Get a list of IDs first

    await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId)
        .get()
        .then((DocumentSnapshot doc) {
      if (!doc.exists) return; // Add safety check
      final data = doc.data() as Map<String, dynamic>;
      // Get the list of IDs from the followed_users field
      artistIds = List<String>.from(data[FFDBIFields.followedUsers.getPath] ?? []);
    }, onError: (e) => print("error getting doc: $e"));

    // Now, loop through the IDs and fetch each artist's full profile
    for (String curId in artistIds) {
      res.add(await Artist.artistFromDB(this, curId));
    }

    return res;
  }

  @override
  Future<List<IImage>?> getImages({required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return null;

    List<String> imageIds = []; // <-- FIX: Get list of image IDs
    await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId)
        .get()
        .then((DocumentSnapshot doc) {
      if (!doc.exists) return; // Add safety check
      final data = doc.data() as Map<String, dynamic>;
      // Get the list of IDs from the 'images' field
      imageIds = List<String>.from(data[FFDBIFields.images.getPath] ?? []);
    }, onError: (e) => print("error getting doc: $e"));

    if (imageIds.isEmpty) {
      return []; // Return an empty list
    }

    // Call the function that gets image data from the 'images' collection
    List<Map<String, String>>? imageDataList =
        await getImageDataById(imageIds, target: target);

    if (imageDataList == null) {
      return null; // Handle error from getImageDataById
    }

    // Convert the data into IImage objects
    List<IImage> res = [];
    for (var imageData in imageDataList) {
      res.add(await ImageObject.imageObjectFactory(imageData));
    }
    return res;
  }

  // ... (getPosts function is fine as a stub) ...
  @override
  Future<List<IPost>?> getPosts({required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return null;

    List<IPost>? res;
    // ... (rest of stub) ...
    print("getPosts is not yet implemented");
    return res;
  }

  // ... (getRandomArtistIds function is fine as a stub) ...
  @override
  Future<List<String>?> getRandomArtistIds({required int max}) async {
    // TODO: implement getRandomArtistIds
    throw UnimplementedError();
  }

  // ... (modifyAssocData function is fine as a stub) ...
  @override
  Future<bool> modifyAssocData(
    String key,
    data, {
    required IArtist target,
  }) async {
    // TODO: implement modifyAssocData
    if (!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  // ... (removeBlocked function is fine) ...
  @override
  Future<bool> removeBlocked(List<IArtist> toUnblock,
      {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    final DocumentReference doc = _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId);

    await _firebase.runTransaction((transaction) async {
      for (IArtist cur in toUnblock) {
        transaction.set(
            doc,
            {
              FFDBIFields.blockedUsers.getPath:
                  FieldValue.arrayRemove([cur.getArtistId])
            },
            SetOptions(merge: true));
      }
    }).then((val) {
      res = true;
      print("Successufly removed specified users from blocklist");
    }, onError: (e) => print("Could not remove users from blocklist: $e"));

    return res;
  }

  // ... (removeFollowing function is fine) ...
  @override
  Future<bool> removeFollowing(List<IArtist> toUnfollow,
      {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    final DocumentReference doc = _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId);

    await _firebase.runTransaction((transaction) async {
      for (IArtist cur in toUnfollow) {
        transaction.set(
            doc,
            {
              FFDBIFields.followedUsers.getPath:
                  FieldValue.arrayRemove([cur.getArtistId])
            },
            SetOptions(merge: true));
      }
    }).then((val) {
      res = true;
      print("Successufly removed specified users from followlist");
    }, onError: (e) => print("Could not remove users from followlist: $e"));

    return res;
  }

  // ... (removeImages function is fine) ...
  @override
  Future<bool> removeImages(List<IImage> toRemove,
      {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;
    bool res = false;
    List<DocumentReference> docs = [];

    for (IImage cur in toRemove) {
      docs.add(_firebase
          .collection(FFDBICollections.images.getPath)
          .doc(cur.getImageId));
    }

    await _firebase.runTransaction((transaction) async {
      for (DocumentReference doc in docs) {
        final snapshot = await transaction.get(doc);
        final List<String> owners = List<String>.from(snapshot.get("owners") ?? []);
        if (!owners.contains(target.getArtistId))
          return; // Early return if the image isn't owned by the artist

        transaction.delete(doc); // Delete the doc
      }
    }).then((val) {
      print("Successfully deleted specified images");
      res = true;
    }, onError: (e) => print("Could not run transaction: $e"));

    return res;
  }

  // ... (removePosts function is fine as a stub) ...
  @override
  Future<bool> removePosts(List<IPost> toRemove, {required IArtist target}) async {
    // TODO: implement removePosts
    if (!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();

    // Note: This implementation should be similar to remove images
  }

  // ... (uploadImages function is fine) ...
  @override
  Future<bool> uploadImages(List<IImage> toAdd, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    await _firebase.runTransaction((transaction) async {
      for (IImage cur in toAdd) {
        final DocumentReference doc = _firebase
            .collection(FFDBICollections.images.getPath)
            .doc(cur.getImageId);

        transaction.set(
            doc, await cur.formatForUpload(), SetOptions(merge: true));
      }

      return;
    }).then((val) {
      res = true;
      print("Successfully uploaded images");
    }, onError: (e) => print("Could not upload images: $e"));

    return res;
  }

  // ... (uploadPosts function is fine) ...
  @override
  Future<bool> uploadPosts(List<IPost> toAdd, {required IArtist target}) async {
    // This implementation mirrors uploadImages
    if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    await _firebase.runTransaction(
      (transaction) async {
        for(IPost cur in toAdd) {
          final DocumentReference doc = _firebase
            .collection(FFDBICollections.posts.getPath)
            .doc(cur.getPostId);
          transaction.set(doc, await (cur as DBIUploadable).formatForUpload(), SetOptions(merge: true));
        }
        return;
      }
    )
    .then(
      (val) {
        res = true;
        print("Successfully uploaded posts");
      },
      onError: (e) => print("Could not upload posts: $e")
    );

    return res;
  }

  @override
  Future<List<Map<String, String>>?> getImageDataById(
      List<String> imageIds,
      {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return null;
    if (imageIds.isEmpty) return [];

    List<Map<String, String>> res = [];

    // 'in' queries are limited to 30 items. This code
    // assumes you're querying for less than 30.
    // A more robust solution would batch these requests.
    try {
      final querySnapshot = await _firebase
          .collection(FFDBICollections.images.getPath)
          .where(FieldPath.documentId, whereIn: imageIds)
          .get();
      
      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        // Check if the target is an owner
        final List<String> owners = List<String>.from(data["owners"] ?? []);
        if (owners.contains(target.getArtistId)) {
          // Convert to Map<String, String> for the factory
          res.add(data.map((key, value) => MapEntry(key, value.toString())));
        }
      }
    } catch (e) {
      print("Could not get image data by ID: $e");
      return null;
    }

    return res;
  }

  // ... (getArtistPFP function is fine) ...
  @override
  Future<IImage?> getArtistPFP({required String artistId}) async {
    IImage? res;
    String imageId = "";

    await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(artistId)
        .get()
        .then((DocumentSnapshot doc) {
      if (!doc.exists) return; // Add safety check
      final data = doc.data() as Map<String, dynamic>;

      imageId = data[FFDBIFields.profilePicture.getPath] ?? "";
    }, onError: (e) => print("error getting pfp: $e"));

    if (imageId.isEmpty) return null;
    
    Map<String, String>? imageData;
    await _firebase
        .collection(FFDBICollections.images.getPath)
        .doc(imageId)
        .get()
        .then((doc) {
          if (!doc.exists) return;
          final data = doc.data() as Map<String, dynamic>;
          // Convert to Map<String, String> for the factory
          imageData = data.map((key, value) => MapEntry(key, value.toString()));
        });
    
    if (imageData != null) {
      res = await ImageObject.imageObjectFactory(imageData!);
    }

    return res;
  }
}