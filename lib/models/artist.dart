import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:art_connect/shared.dart';

class Artist implements IArtist {
  final String _id;
  String _uname, _bio;
  IImage _pfp;

  Artist(this._id, this._uname, this._bio, this._pfp);
  factory Artist.factory(Map<String, String> data) {
    String? id, uname, bio;
    IImage? pfp;

    for(String key in data.keys) {
      switch(key) {
        case "artistId": id = data[key];
        case "username": uname = data[key];
        case "biography": bio = data[key];
        case "profile_picture": pfp = ImageObject.fromDB(data[key]);
      }
    }
    if(!checkNulls([id, uname, bio, pfp])) throw InvalidArgumentError();

    return Artist(id as String, uname as String, bio as String, pfp as IImage);
      // Yeah the typecasting is icky but checkNulls will throw an exception and prevent this from happening
  }
  // TODO: Implement Artist.fromDB() constructor

  @override String get getArtistId => _id;
  @override String get getUsername => _uname;
  @override String get getBiography => _bio;
  @override IImage get getProfilePicture => _pfp;

  @override set setUsername(String newUname) {_uname = newUname;}     // TODO: Consider constraints
  @override set setBiography(String newBio) {_bio = newBio;}          // TODO: Consider constraints
  @override set setProfilePicture(IImage newImage) {_pfp = newImage;} // TODO: Consider constraints
}