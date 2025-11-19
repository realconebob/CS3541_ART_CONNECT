import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/security.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

// Use the docs
// https://firebase.google.com/docs/firestore/manage-data/add-data

enum FFDBIDocs {
  // DO NOT EVER EDIT THESE STRINGS. IT *WILL* BREAK THE DATABASE!
    // IN GENERAL, DO NOT EDIT STRINGS IN THIS FILE ONCE A COMMIT HAS BEEN MADE. IT WILL BREAK THINGS
  blockedUsers("blocked_users"),
  followedUsers("followed_users"),
  posts("posts"),
  images("images");

  final String _path;
  const FFDBIDocs(this._path);
  @override String toString() => _path;
}

class FlutterFireDBI implements DBI {
  static final FlutterFireDBI _instance = FlutterFireDBI._();
  final FirebaseFirestore _firebase;
  final Security _secgate;

  FlutterFireDBI._():
    _firebase = FirebaseFirestore.instance,
    _secgate  = Security();

  factory FlutterFireDBI() {
    return _instance;
  }

  @override
  Future<bool> addBlocked(List<IArtist> toBlock, {required IArtist target}) async {
    if(!_secgate.checkAuth(target)) return false;
    // TODO: Check to see that firebase is active / can be reached

    bool res = false;
    for(IArtist curArtist in toBlock) {
      _firebase
        .collection(target.getArtistId)
        .doc(FFDBIDocs.blockedUsers.toString())
        .update({
          "entries":
          FieldValue.arrayUnion([{
              "timestamp": FieldValue.serverTimestamp(),
              "artistId": curArtist.getArtistId
            }
          ])
        })

        .then((value) {
          // Maybe do some other checks
          res = true;
          return;
        })

        .catchError((err) { // TODO: For testing purposes. Find out if useful. If not, remove
          print("Could not block user: $err");
        });
    }

    return res;
  }

  @override
  Future<bool> addFollowing(List<IArtist> toFollow, {required IArtist target}) async {
    if(!_secgate.checkAuth(target)) return false;

    bool res = false;
    for(IArtist curArtist in toFollow) {
      await _firebase
        .collection(target.getArtistId)
        .doc(FFDBIDocs.followedUsers.toString())
        .update({
          "entries":
          FieldValue.arrayUnion([{
            "timestamp": FieldValue.serverTimestamp(),
            "artistId": curArtist.getArtistId
          }])
        })

        .then(
          (value) {
            res = true;
          }
        )

        .catchError(
          (e) {

          }
        );
    }

    return res;
  }

  @override
  Future<Map<String, dynamic>?> getArtistAssocInfo({required String artistId}) async {
    Map<String, dynamic>? res;
    await _firebase
      .collection(artistId)
      .doc(/* TODO: Figure out how to iterate over all documents */)
      .get()
      .then(
        (DocumentSnapshot doc) {
          final data = doc.data() as Map<String, dynamic>;
          res = <String, dynamic>{};
          for(String key in data.keys) {
            // TODO: Populate the results map
          }
        },
        onError: (e) => print("error getting doc: $e")
      );

    return res;
  }

  @override
  Future<List<IArtist>?> getBlocked({required IArtist target}) async {
    if(!_secgate.checkAuth(target)) return null;

    List<IArtist>? res;
    await _firebase
      .collection(target.getArtistId)
      .doc(FFDBIDocs.blockedUsers.toString())
      .get()
      .then(
        (DocumentSnapshot doc) {
          final data = doc.data() as Map<String, dynamic>;
          res = <IArtist>[];
          for(String key in data.keys) {
            // TODO: Use factory to populate artists
          }
        },
        onError: (e) => print("error getting doc: $e")
      );

    return res;
  }

  @override
  Future<List<IArtist>?> getFollowing({required IArtist target}) async {
    if(!_secgate.checkAuth(target)) return null;

    List<IArtist>? res;
    await _firebase
      .collection(target.getArtistId)
      .doc(FFDBIDocs.followedUsers.toString())
      .get()
      .then(
        (DocumentSnapshot doc) {
          final data = doc.data() as Map<String, dynamic>;
          res = <IArtist>[];
          for(String key in data.keys) {
            // TODO: Use factory to populate artists
          }
        },
        onError: (e) => print("error getting doc: $e")
      );

    return res;
  }

  @override
  Future<List<IImage>?> getImages({required IArtist target}) async {
    if(!_secgate.checkAuth(target)) return null;

    List<IImage>? res;
    await _firebase
      .collection(target.getArtistId)
      .doc(FFDBIDocs.images.toString())
      .get()
      .then(
        (DocumentSnapshot doc) {
          final data = doc.data() as Map<String, dynamic>;
          res = <IImage>[];
          for(String key in data.keys) {
            // TODO: Use factory to populate images
          }
        },
        onError: (e) => print("error getting doc: $e")
      );

    return res;
  }

  static DBI get getInstance => _instance;

  @override
  Future<List<IPost>?> getPosts({required IArtist target}) async {
    if(!_secgate.checkAuth(target)) return null;

    List<IPost>? res;
    await _firebase
      .collection(target.getArtistId)
      .doc(FFDBIDocs.images.toString())
      .get()
      .then(
        (DocumentSnapshot doc) {
          final data = doc.data() as Map<String, dynamic>;
          res = <IPost>[];
          for(String key in data.keys) {
            // TODO: Use factory to populate posts
          }
        },
        onError: (e) => print("error getting doc: $e")
      );

    return res;
  }

  @override
  Future<List<String>?> getRandomArtistIds({required int max}) async {
    try {
      final querySnapshot = await _firebase.collection("artists").get();

      List<String> allIds = querySnapshot.docs.map((doc) => doc.id).toList();
          allIds.shuffle();
          print(querySnapshot.docs.length);
          print(allIds);
          print(allIds.take(max));
          print(allIds.take(max).toList());
          return allIds.take(max).toList();

    } catch (e) {
      print("Error fetching artist IDs: $e");
      return [];
    }

  }

  @override
  Future<bool> modifyAssocData(String key, data, {required IArtist target}) async {
    // TODO: implement modifyAssocData
    if(!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  Future<bool> removeBlocked(List<IArtist> toUnblock, {required IArtist target}) async {
    // TODO: implement removeBlocked
    if(!_secgate.checkAuth(target)) return false;

    bool res = false;
    for(IArtist curArtist in toUnblock) {
      _firebase
        .collection(target.getArtistId)
        .doc(FFDBIDocs.blockedUsers.toString())
        .update({
          "entries":
          FieldValue.arrayRemove([{
              "artistId": curArtist.getArtistId
            }
          ])
        })

        .then((value) {
          // Maybe do some other checks
          res = true;
          return;
        })

        .catchError((err) { // TODO: For testing purposes. Find out if useful. If not, remove
          print("Could not block user: $err");
        });
    }

    // TODO: Not sure if arrayRemove will actually remove the thing properly. If not, I can just remove the timestamp and make it a normal array of ids

    return res;
  }

  @override
  Future<bool> removeFollowing(List<IArtist> toUnfollow, {required IArtist target}) async {
    // TODO: implement removeFollowing
    if(!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  Future<bool> removeImages(List<IImage> toRemove, {required IArtist target}) async {
    // TODO: implement removeImages
    if(!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  Future<bool> removePosts(List<IPost> toRemove, {required IArtist target}) async {
    // TODO: implement removePosts
    if(!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  Future<bool> uploadImages(List<IImage> toAdd, {required IArtist target}) async {
    // TODO: implement uploadImages
    if(!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  Future<bool> uploadPosts(List<IPost> toAdd, {required IArtist target}) async {
    // TODO: implement uploadPosts
    if(!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  Future<List<Map<String, String>>?> getImageDataById(List<String> imageIds, {required IArtist target}) {
    // TODO: implement getImagesById
        // Have fun
    throw UnimplementedError();
  }

  @override
  Future<IImage?> getArtistPFP({required String artistId}) {
    // TODO: Implement
    throw UnimplementedError();
  }

}