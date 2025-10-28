import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';

abstract interface class DBI {
  // TODO: Consider other operations like updating username/profile name, profile pic, etc.

  static DBI get getInstance => throw UnimplementedError();

  List<String>?  getRandomArtistIds({required int max});
  List<IImage>?  getImages({required IArtist target});
  List<IPost>?   getPosts({required IArtist target});
  List<IArtist>? getFollowing({required IArtist target});
  List<IArtist>? getBlocked({required IArtist target});
  Map<String, dynamic>? getArtistAssocInfo({required IArtist target});

  bool uploadImages(List<IImage> toAdd, {required IArtist target});
  bool removeImages(List<IImage> toRemove, {required IArtist target});

  bool uploadPosts(List<IPost> toAdd, {required IArtist target});
  bool removePosts(List<IPost> toRemove, {required IArtist target});

  bool addFollowing(List<IArtist> toFollow, {required IArtist target});
  bool removeFollowing(List<IArtist> toUnfollow, {required IArtist target});

  bool addBlocked(List<IArtist> toBlock, {required IArtist target});
  bool removeBlocked(List<IArtist> toUnblock, {required IArtist target});

  bool modifyAssocData(String key, dynamic data, {required IArtist target});
}