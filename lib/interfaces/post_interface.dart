import "artist_interface.dart";

abstract interface class IPost {
  String get getPostId;
  IArtist get getArtist;
  List<IPost> get getComments;
  int get getLikes;
  int get getDislikes;

  // TODO: Consider setters
}
