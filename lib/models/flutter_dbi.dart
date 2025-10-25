import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';

class FlutterDbi implements DBI{
  @override
  bool addBlocked(List<IArtist> toBlock, {required String artistId}) {
    // TODO: implement addBlocked
    throw UnimplementedError();
  }

  @override
  bool addFollowing(List<IArtist> toFollow, {required String artistId}) {
    // TODO: implement addFollowing
    throw UnimplementedError();
  }

  @override
  Map<String, dynamic> getArtistAssocInfo({required String artistId}) {
    // TODO: implement getArtistAssocInfo
    throw UnimplementedError();
  }

  @override
  List<IArtist> getBlocked({required String artistId}) {
    // TODO: implement getBlocked
    throw UnimplementedError();
  }

  @override
  List<IArtist> getFollowing({required String artistId}) {
    // TODO: implement getFollowing
    throw UnimplementedError();
  }

  @override
  List<IImage> getImages({required String artistId}) {
    // TODO: implement getImages
    throw UnimplementedError();
  }

  @override
  // TODO: implement getInstance
  DBI get getInstance => throw UnimplementedError();

  @override
  List<IPost> getPosts({required String artistId}) {
    // TODO: implement getPosts
    throw UnimplementedError();
  }

  @override
  List<String> getRandomArtistIds({required int max}) {
    // TODO: implement getRandomArtistIds
    throw UnimplementedError();
  }

  @override
  bool modifyAssocData(String key, data, {required String artistId}) {
    // TODO: implement modifyAssocData
    throw UnimplementedError();
  }

  @override
  bool removeBlocked(List<IArtist> toUnblock, {required String artistId}) {
    // TODO: implement removeBlocked
    throw UnimplementedError();
  }

  @override
  bool removeFollowing(List<IArtist> toUnfollow, {required String artistId}) {
    // TODO: implement removeFollowing
    throw UnimplementedError();
  }

  @override
  bool removeImages(List<IImage> toRemove, {required String artistId}) {
    // TODO: implement removeImages
    throw UnimplementedError();
  }

  @override
  bool removePosts(List<IPost> toRemove, {required String artistId}) {
    // TODO: implement removePosts
    throw UnimplementedError();
  }

  @override
  bool uploadImages(List<IImage> toAdd, {required String artistId}) {
    // TODO: implement uploadImages
    throw UnimplementedError();
  }

  @override
  bool uploadPosts(List<IPost> toAdd, {required String artistId}) {
    // TODO: implement uploadPosts
    throw UnimplementedError();
  }

}