import "package:art_connect/interfaces/database_interface.dart";
import "image_interface.dart";

abstract interface class IArtist implements DBIUploadable {
  String get getArtistId;
  String get getUsername;
  String get getBiography;
  IImage get getProfilePicture;

  set setUsername(String newUname);
  set setBiography(String newBio);
  set setProfilePicture(IImage newImage);
}
