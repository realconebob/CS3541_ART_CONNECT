import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/shared.dart';

// 1. Add DBIUploadable to the class definition
class Artist implements IArtist, DBIUploadable {
  final String _id;
  String _uname, _bio;
  IImage? _pfp; // Make this nullable

  Artist(this._id, this._uname, this._bio, this._pfp);
  
  static Future<Artist> artistFactory(
    DBI database,
    Map<String, String> data,
  ) async {
    String? id = data["artistId"];
    String uname = data["username"] ?? "Unknown Artist";
    String bio = data["biography"] ?? "No biography.";
    
    IImage? pfp;
    String? pfpId = data["pfp_id"];
    
    // Only try to fetch PFP if we have an ID
    if (pfpId != null && pfpId.isNotEmpty) {
       try {
         pfp = await database.getArtistPFP(artistId: castOrExcept<String>(id));
       } catch (e) {
         print("Warning: Could not fetch PFP for artist $uname: $e");
       }
    }

    // We loosen the check here. Only ID is strictly required.
    if (id == null) throw InvalidArgumentError("Artist ID is missing");

    return Artist(id, uname, bio, pfp);
  }

  static Future<Artist> artistFromDB(DBI database, String artistId) async {
    Map<String, dynamic>? dbres =
        await database.getArtistAssocInfo(artistId: artistId);
        
    if (dbres == null) {
      // Fallback if artist not found, preventing crash
      return Artist(artistId, "Unknown", "User not found", null);
    }

    Map<String, String> stringData =
        dbres.map((key, value) => MapEntry(key, value.toString()));
        
    // Ensure ID is passed for the factory
    if (!stringData.containsKey("artistId")) {
        stringData["artistId"] = artistId;
    }

    return Artist.artistFactory(database, stringData);
  }

  @override String get getArtistId => _id;
  @override String get getUsername => _uname;
  @override String get getBiography => _bio;
  
  // Simplified PFP getter to satisfy interface but allow null internally
  @override IImage get getProfilePicture {
      if (_pfp == null) {
          throw UnimplementedError("No profile picture set"); 
      }
      return _pfp!;
  }
  
  // Helper to check if pfp exists without crashing
  bool get hasProfilePicture => _pfp != null;

  @override set setUsername(String newUname) { _uname = newUname; } 
  @override set setBiography(String newBio) { _bio = newBio; } 
  @override set setProfilePicture(IImage newImage) { _pfp = newImage; } 

  @override
  Future<Map<String, String>> formatForUpload() async {
    return {
      'artistId': _id,
      'username': _uname,
      'biography': _bio,
      'pfp_id': _pfp?.getImageId ?? "", 
    };
  }
}