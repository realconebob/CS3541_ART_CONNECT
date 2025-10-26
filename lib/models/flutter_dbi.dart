import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/security.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class FlutterDbi implements DBI {
  static final FlutterDbi _instance = FlutterDbi._();
  final FirebaseFirestore _firebase;
  final Security _secgate;

  FlutterDbi._():
    _firebase = FirebaseFirestore.instance,
    _secgate  = Security();

  factory FlutterDbi() {
    return _instance;
  }

  @override
  bool addBlocked(List<IArtist> toBlock, {required String artistId}) {
    if(!_secgate.checkAuth(artistId)) return false;
    // TODO: Check to see that firebase is active / can be reached

    for(IArtist curArtist in toBlock) {
      _firebase.collection(artistId).add({
        "timestamp": FieldValue.serverTimestamp(),
        "artistId": curArtist.getArtistId
      });
    }

    // TODO: Check to see if everything was added properly

    return true;
  }

  @override
  bool addFollowing(List<IArtist> toFollow, {required String artistId}) {
    // TODO: implement addFollowing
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
  // TODO: implement getInstance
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