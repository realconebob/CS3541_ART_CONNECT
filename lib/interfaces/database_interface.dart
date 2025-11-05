import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';

abstract interface class DBI {
  // TODO: Consider other operations like updating username/profile name, profile pic, etc.

  static DBI get getInstance => throw UnimplementedError();

  Future<List<String>?> getRandomArtistIds({required int max});
  Future<List<IImage>?> getImages({required IArtist target});
  Future<List<IPost>?> getPosts({required IArtist target});
  Future<List<IArtist>?> getFollowing({required IArtist target});
  Future<List<IArtist>?> getBlocked({required IArtist target});
  Future<Map<String, dynamic>?> getArtistAssocInfo({required String artistId});
  Future<List<Map<String, String>>?> getImageDataById(
    List<String> imageIds, {
    required IArtist target,
  });
  Future<IImage?> getArtistPFP({required String artistId});

  Future<bool> uploadImages(List<IImage> toAdd, {required IArtist target});
  Future<bool> removeImages(List<IImage> toRemove, {required IArtist target});

  Future<bool> uploadPosts(List<IPost> toAdd, {required IArtist target});
  Future<bool> removePosts(List<IPost> toRemove, {required IArtist target});

  Future<bool> addFollowing(List<IArtist> toFollow, {required IArtist target});
  Future<bool> removeFollowing(
    List<IArtist> toUnfollow, {
    required IArtist target,
  });

  Future<bool> addBlocked(List<IArtist> toBlock, {required IArtist target});
  Future<bool> removeBlocked(
    List<IArtist> toUnblock, {
    required IArtist target,
  });

  Future<bool> modifyAssocData(
    String key,
    dynamic data, {
    required IArtist target,
  });
}

abstract interface class DBIUploadable {
  Future<Map<String, String>> formatForUpload();
}
