import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/security.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

enum FFDBIDocs {
  // DO NOT EVER EDIT THESE STRINGS. IT *WILL* BREAK THE DATABASE!
    // IN GENERAL, DO NOT EDIT STRINGS IN THIS FILE ONCE A COMMIT HAS BEEN MADE. IT WILL BREAK THINGS
  blockedUsers("blocked_users"),
  followedUsers("followed_users"),
  posts("posts");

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
  bool addBlocked(List<IArtist> toBlock, {required String artistId}) {
    if(!_secgate.checkAuth(artistId)) return false;
    // TODO: Check to see that firebase is active / can be reached

    for(IArtist curArtist in toBlock) {
      _firebase
        .collection(artistId)
        .doc(FFDBIDocs.blockedUsers.toString())
        .update({
          "entries":
          FieldValue.arrayUnion([{
              "timestamp": FieldValue.serverTimestamp(),
              "artistId": curArtist.getArtistId
            }
          ])
        })

        .then((value) { // TODO: For testing purposes. Find out if useful. If not, remove
          print("Blocked user successfully");
          return;
        })

        .catchError((err) { // TODO: For testing purposes. Find out if useful. If not, remove
          print("Could not block user: $err");
        });

      // I think this is right
      // TODO: Test this behavior to check that it's correct before running off and implementing everything else off this
    }

    // TODO: Check to see if everything was added properly

    return true;
  }

  @override
  bool addFollowing(List<IArtist> toFollow, {required String artistId}) {
    if(!_secgate.checkAuth(artistId)) return false;



    throw UnimplementedError();
  }

  @override
  Map<String, dynamic>? getArtistAssocInfo({required String artistId}) {
    // TODO: implement getArtistAssocInfo
    if(!_secgate.checkAuth(artistId)) return null;
    throw UnimplementedError();
  }

  @override
  List<IArtist>? getBlocked({required String artistId}) {
    // TODO: implement getBlocked
    if(!_secgate.checkAuth(artistId)) return null;
    throw UnimplementedError();
  }

  @override
  List<IArtist>? getFollowing({required String artistId}) {
    // TODO: implement getFollowing
    if(!_secgate.checkAuth(artistId)) return null;
    throw UnimplementedError();
  }

  @override
  List<IImage>? getImages({required String artistId}) {
    // TODO: implement getImages
    if(!_secgate.checkAuth(artistId)) return null;
    throw UnimplementedError();
  }

  @override
  DBI get getInstance => _instance;

  @override
  List<IPost>? getPosts({required String artistId}) {
    // TODO: implement getPosts
    if(!_secgate.checkAuth(artistId)) return null;
    throw UnimplementedError();
  }

  @override
  List<String>? getRandomArtistIds({required int max}) {
    // TODO: implement getRandomArtistIds
    throw UnimplementedError();
  }

  @override
  bool modifyAssocData(String key, data, {required String artistId}) {
    // TODO: implement modifyAssocData
    if(!_secgate.checkAuth(artistId)) return false;
    throw UnimplementedError();
  }

  @override
  bool removeBlocked(List<IArtist> toUnblock, {required String artistId}) {
    // TODO: implement removeBlocked
    if(!_secgate.checkAuth(artistId)) return false;
    throw UnimplementedError();
  }

  @override
  bool removeFollowing(List<IArtist> toUnfollow, {required String artistId}) {
    // TODO: implement removeFollowing
    if(!_secgate.checkAuth(artistId)) return false;
    throw UnimplementedError();
  }

  @override
  bool removeImages(List<IImage> toRemove, {required String artistId}) {
    // TODO: implement removeImages
    if(!_secgate.checkAuth(artistId)) return false;
    throw UnimplementedError();
  }

  @override
  bool removePosts(List<IPost> toRemove, {required String artistId}) {
    // TODO: implement removePosts
    if(!_secgate.checkAuth(artistId)) return false;
    throw UnimplementedError();
  }

  @override
  bool uploadImages(List<IImage> toAdd, {required String artistId}) {
    // TODO: implement uploadImages
    if(!_secgate.checkAuth(artistId)) return false;
    throw UnimplementedError();
  }

  @override
  bool uploadPosts(List<IPost> toAdd, {required String artistId}) {
    // TODO: implement uploadPosts
    if(!_secgate.checkAuth(artistId)) return false;
    throw UnimplementedError();
  }

}