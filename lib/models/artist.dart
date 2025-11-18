import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/shared.dart';

// 1. Add DBIUploadable to the class definition
class Artist implements IArtist, DBIUploadable {
  final String _id;
  String _uname, _bio;
  IImage _pfp;

  Artist(this._id, this._uname, this._bio, this._pfp);
  static Future<Artist> artistFactory(
    DBI database,
    Map<String, String> data,
  ) async {
    String? id, uname, bio;
    IImage? pfp;

    id = data["artistId"];
    uname = data["username"];
    bio = data["biography"];
    
    // We get the pfpId, not the full pfp object
    String? pfpId = data["pfp_id"];
    if (pfpId != null) {
      // Use the artist ID to get the PFP, not the ID again
      pfp = await database.getArtistPFP(artistId: castOrExcept<String>(id));
    } else {
      // TODO: Handle artist with no profile picture
      // For now, we'll throw an error, but you might want a default image
      throw InvalidArgumentError("Artist data from DB has no pfp_id");
    }


    if (!checkNulls([id, uname, bio, pfp])) throw InvalidArgumentError();

    return Artist(id as String, uname as String, bio as String, pfp as IImage);
    // Yeah the typecasting is icky but checkNulls will throw an exception and prevent this from happening
  }

  static Future<Artist> artistFromDB(DBI database, String artistId) async {
    Map<String, dynamic>? dbres =
        await database.getArtistAssocInfo(artistId: artistId);
    if (dbres == null) throw InvalidArgumentException("Artist not found in DB");

    // Convert Map<String, dynamic> to Map<String, String>
    Map<String, String> stringData =
        dbres.map((key, value) => MapEntry(key, value.toString()));

    return Artist.artistFactory(database, stringData);
  }

  @override
  String get getArtistId => _id;
  @override
  String get getUsername => _uname;
  @override
  String get getBiography => _bio;
  @override
  IImage get getProfilePicture => _pfp;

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

  // 2. ADD THE MISSING METHOD
  @override
  Future<Map<String, String>> formatForUpload() async {
    // This formats the artist's public data to be saved in the 'artists' collection
    return {
      'artistId': _id,
      'username': _uname,
      'biography': _bio,
      'pfp_id': _pfp.getImageId, 
    };
  }
}