import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/shared.dart';
import 'image_object.dart';


class Artist implements IArtist {
  final String _id;
  String _uname, _bio;
  IImage _pfp;

  Artist(this._id, this._uname, this._bio, this._pfp);
  static Future<Artist> artistFactory(DBI database, Map<String, String> data) async {
    String? id, uname, bio;
    IImage? pfp;

    id = data["artistId"];
    uname = data["username"];
    bio = "No bio"; // data["biography"];
    pfp ??=  ImageObject.placeholder(); // await database.getArtistPFP(artistId: castOrExcept<String>(id));

    if (!checkNulls([id, uname, bio])) throw Exception("Invalid data for Artist creation: $data");

    return Artist(id as String, uname as String, bio, pfp);
    // Yeah the typecasting is icky but checkNulls will throw an exception and prevent this from happening
  }

  static Future<Artist> artistFromDB(DBI database, String artistId) async {
    Map<String, dynamic> dbres = castOrExcept<Map<String, dynamic>>(
      await database.getArtistAssocInfo(artistId: artistId),
    );


    return Artist.artistFactory(database, <String, String>{
      "artistId": artistId,
      "username": castOrExcept<String>(dbres["username"]),
      "biography": 'no bio'
    });
  }

  @override String get getArtistId => _id;
  @override String get getUsername => _uname;
  @override String get getBiography => _bio;
  @override IImage get getProfilePicture => _pfp;

  @override
  set setUsername(String newUname) {
    _uname = newUname;
  } // TODO: Consider constraints

  @override
  set setBiography(String newBio) {
    _bio = newBio;
  } // TODO: Consider constraints

  @override
  set setProfilePicture(IImage newImage) {
    _pfp = newImage;
  } // TODO: Consider constraints

  @override
  Future<Map<String, String>> formatForUpload() async {
    return <String, String>{
      "username": getUsername,
      "biography": getBiography,
      "profile_picture": getProfilePicture.getImageId
    };
  }
}
