import "image_interface.dart";

abstract interface class IArtist {
  IImage get getProfilePicture;
  String get getArtistId;
  String get getUsername;
  String get getBiography;
}
