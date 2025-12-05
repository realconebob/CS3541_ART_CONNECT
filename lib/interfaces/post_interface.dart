import "package:art_connect/interfaces/database_interface.dart";
import "artist_interface.dart";

abstract interface class IPost implements DBIUploadable {
  String get getPostId;
  Set<IArtist> get getArtists;
  List<String> get getComments;
  int get getLikes;
  int get getDislikes;

  set setArtists(Set<IArtist> artists);
  set setComments(List<String> comments);
  set setLikes(int likes);
  set setDislikes(int dislikes);

  set addArtists(Set<IArtist> artists);
  set addComments(List<String> comments);
  set addLikes(int likes);
  set addDislikes(int dislikes);

  set delArtists(Set<IArtist> artists);
  set delComments(List<String> comments);
  set delLikes(int likes);
  set delDislikes(int dislikes);
}
