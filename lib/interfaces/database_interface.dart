import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';

abstract interface class DBI {
  DBI get getInstance;

  List<String> getRandomArtistIds({required int max});
  List<IImage> getImages({required String artistId});
  List<IPost> getPosts({required String artistId});
  List<IArtist> getFollowing({required String artistId});
  List<IArtist> getBlocked({required String artistId});
  Map<String, dynamic> getArtistAssocInfo({required String artistId});

  // TODO: Consider setters / rest of CRUD operations
}