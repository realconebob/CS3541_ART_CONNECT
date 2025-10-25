import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';

class FlutterDbi implements DBI{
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

}