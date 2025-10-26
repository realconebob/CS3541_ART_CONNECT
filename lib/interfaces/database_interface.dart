import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';

abstract interface class DBI {
  // TODO: Consider other operations like updating username/profile name, profile pic, etc.

  DBI get getInstance;

  List<String>?  getRandomArtistIds({required int max});
  List<IImage>?  getImages({required String artistId});
  List<IPost>?   getPosts({required String artistId});
  List<IArtist>? getFollowing({required String artistId});
  List<IArtist>? getBlocked({required String artistId});
  Map<String, dynamic>? getArtistAssocInfo({required String artistId});

  bool uploadImages(List<IImage> toAdd, {required String artistId});
  bool removeImages(List<IImage> toRemove, {required String artistId});

  bool uploadPosts(List<IPost> toAdd, {required String artistId});
  bool removePosts(List<IPost> toRemove, {required String artistId});

  bool addFollowing(List<IArtist> toFollow, {required String artistId});
  bool removeFollowing(List<IArtist> toUnfollow, {required String artistId});

  bool addBlocked(List<IArtist> toBlock, {required String artistId});
  bool removeBlocked(List<IArtist> toUnblock, {required String artistId});

  bool modifyAssocData(String key, dynamic data, {required String artistId});
}