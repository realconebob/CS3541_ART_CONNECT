import 'dart:math';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart'; // Import for DBIUploadable
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/shared.dart';

class GenericPost implements IPost, DBIUploadable {
  String _postId = "";
  String _ownerId = "";
  String _title = "";
  String _description = "";
  String _postType = "Post";
  final Set<IArtist> _artists;
  final List<IPost> _comments;
  int _likes = 0, _dislikes = 0;

  GenericPost(
    String postId,
    String ownerId,
    String title,
    String description,
    String postType,
    Set<IArtist> artists,
    List<IPost> comments,
    int likes, int dislikes)

    : _artists = <IArtist>{}, _comments = <IPost>[]

    {
    _postId = postId;
    _ownerId = ownerId;
    _title = title;
    _description = description;
    _postType = postType;
    setArtists = artists;
    setComments = comments;
    setLikes = likes;
    setDislikes = dislikes;
  }

  static Future<IPost> genericPostFactory(DBI db, Map<String, String> data, {required IArtist target}) async {
    String postId = data["postId"] ?? "";
    String ownerId = data["ownerId"] ?? target.getArtistId; // Default to target ID if missing
    String title = data["title"] ?? "";
    String description = data["description"] ?? "";
    String postType = data["postType"] ?? "Post";

    int likes = int.tryParse(data["likes"] ?? "0") ?? 0;
    int dislikes = int.tryParse(data["dislikes"] ?? "0") ?? 0;

    Set<IArtist> artists = {};
    List<IPost> comments = [];

    return GenericPost(postId, ownerId, title, description, postType, artists, comments, likes, dislikes);
  }

  static Future<List<IPost>> fromDB(DBI db, List<String> postIds, {required IArtist target}) async {
    // Implemented in Chris' branch
    return [];
  }

  @override String get getPostId => _postId;
  @override Set<IArtist> get getArtists => _artists;
  @override List<IPost> get getComments => _comments;
  @override int get getLikes => _likes;
  @override int get getDislikes => _dislikes;

  @override set setArtists(Set<IArtist> artists) {
    _artists.clear();
    _artists.addAll(artists);
  }

  @override set setComments(List<IPost> comments) {
    _comments.clear();
    _comments.addAll(comments);
  }

  @override set setLikes(int likes) {
    if(likes < 0) throw InvalidArgumentException();
    _likes = likes;
  }

  @override set setDislikes(int dislikes) {
    if(dislikes < 0) throw InvalidArgumentException();
    _dislikes = dislikes;
  }

  @override set addArtists(Set<IArtist> artists) {
    _artists.addAll(artists);
  }

  @override set addComments(List<IPost> comments) {
    _comments.addAll(comments);
  }

  @override set addLikes(int likes) {
    if(likes <= 0) throw InvalidArgumentException();
    _likes += likes;
  }

  @override set addDislikes(int dislikes) {
    if(dislikes <= 0) throw InvalidArgumentException();
    _dislikes += dislikes;
  }

  @override set delArtists(Set<IArtist> artists) {
    _artists.removeAll(artists);
  }

  @override set delComments(List<IPost> comments) {
    for(IPost comment in comments) {
      _comments.remove(comment);
    }
  }

  @override set delLikes(int likes) {
    if(likes <= 0) throw InvalidArgumentException();
    _likes = max(0, _likes - likes);
  }

  @override set delDislikes(int dislikes) {
    if(dislikes <= 0) throw InvalidArgumentException();
    _dislikes = max(0, _dislikes - dislikes);
  }

  @override
  Future<Map<String, String>> formatForUpload() async {
    return {
        "postId": _postId,
        "ownerId": _ownerId,
        "title": _title,
        "description": _description,
        "postType": _postType,
        "likes": "$getLikes",
        "dislikes": "$getDislikes",
    };
  }
}