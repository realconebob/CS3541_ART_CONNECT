import "image_interface.dart";

abstract interface class IArtist {
  String get getArtistId;
  String get getUsername;
  String get getBiography;
  IImage get getProfilePicture;

  set setUsername(String newUname);
  set setBiography(String newBio);
  set setProfilePicture(IImage newImage);
}
