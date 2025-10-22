import 'package:art_connect/models/image_object.dart';

abstract interface class DBI {
  DBI get getInstance;

  List<String> getRandomArtistIds({required int max});
  List<ImageObject> getImages({required String artistId});
  List<Post> getPosts({required String artistId});
  List<Artist> getFollowing({required String artistId});
  List<Artist> getBlocked({required String artistId});
  Map<String, dynamic> getArtistAssocInfo({required String artistId});
}