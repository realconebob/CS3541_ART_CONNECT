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
  posts("posts");

  final String _path;
  const FFDBIDocs(this._path);
  @override
  String toString() => _path;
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

  @override
  bool addBlocked(List<IArtist> toBlock, {required IArtist target}) {
    if (!_secgate.checkAuth(target)) return false;
    // TODO: Check to see that firebase is active / can be reached

    for (IArtist curArtist in toBlock) {
      _firebase
          .collection(target.getArtistId)
          .doc(FFDBIDocs.blockedUsers.toString())
          .update({
            "entries": FieldValue.arrayUnion([
              {
                "timestamp": FieldValue.serverTimestamp(),
                "artistId": curArtist.getArtistId,
              },
            ]),
          })
          .then((value) {
            // TODO: For testing purposes. Find out if useful. If not, remove
            print("Blocked user successfully");
            return;
          })
          .catchError((err) {
            // TODO: For testing purposes. Find out if useful. If not, remove
            print("Could not block user: $err");
          });

      // I think this is right
      // TODO: Test this behavior to check that it's correct before running off and implementing everything else off this
    }

    // TODO: Check to see if everything was added properly

    return true;
  }

  @override
  bool addFollowing(List<IArtist> toFollow, {required IArtist target}) {
    if (!_secgate.checkAuth(target)) return false;

    throw UnimplementedError();
  }

  @override
  Map<String, dynamic>? getArtistAssocInfo({required IArtist target}) {
    // TODO: implement getArtistAssocInfo
    if (!_secgate.checkAuth(target)) return null;
    throw UnimplementedError();
  }

  @override
  List<IArtist>? getBlocked({required IArtist target}) {
    // TODO: implement getBlocked
    if (!_secgate.checkAuth(target)) return null;
    throw UnimplementedError();
  }

  @override
  List<IArtist>? getFollowing({required IArtist target}) {
    // TODO: implement getFollowing
    if (!_secgate.checkAuth(target)) return null;
    throw UnimplementedError();
  }

  @override
  List<IImage>? getImages({required IArtist target}) {
    // TODO: implement getImages
    if (!_secgate.checkAuth(target)) return null;
    throw UnimplementedError();
  }

  static DBI get getInstance => _instance;

  @override
  List<IPost>? getPosts({required IArtist target}) {
    // TODO: implement getPosts
    if (!_secgate.checkAuth(target)) return null;
    throw UnimplementedError();
  }

  @override
  List<String>? getRandomArtistIds({required int max}) {
    // TODO: implement getRandomArtistIds
    throw UnimplementedError();
  }

  @override
  bool modifyAssocData(String key, data, {required IArtist target}) {
    // TODO: implement modifyAssocData
    if (!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  bool removeBlocked(List<IArtist> toUnblock, {required IArtist target}) {
    // TODO: implement removeBlocked
    if (!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  bool removeFollowing(List<IArtist> toUnfollow, {required IArtist target}) {
    // TODO: implement removeFollowing
    if (!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  bool removeImages(List<IImage> toRemove, {required IArtist target}) {
    // TODO: implement removeImages
    if (!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  bool removePosts(List<IPost> toRemove, {required IArtist target}) {
    // TODO: implement removePosts
    if (!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  bool uploadImages(List<IImage> toAdd, {required IArtist target}) {
    // TODO: implement uploadImages
    if (!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }

  @override
  bool uploadPosts(List<IPost> toAdd, {required IArtist target}) {
    // TODO: implement uploadPosts
    if (!_secgate.checkAuth(target)) return false;
    throw UnimplementedError();
  }
}
