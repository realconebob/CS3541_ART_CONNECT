import 'dart:math';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/artist.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/shared.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GenericPost implements IPost {
  String _postId = "";
  final Set<IArtist> _artists;
  final List<String> _comments;
  int _likes = 0, _dislikes = 0;

  GenericPost(
    String postId,
    Set<IArtist> artists,
    List<String> comments,
    int likes,
    int dislikes,
    String profileImagePath,
  ) : _artists = <IArtist>{},
      _comments = <String>[] {
    _postId = postId;
    setArtists = artists;
    setComments = comments;
    setLikes = likes;
    setDislikes = dislikes;
  }

  static Future<IPost> genericPostFactory(DBI db, Map<String, String> data, {required IArtist target}) async {
    String postId;
    Set<IArtist>? artists;
    List<String>? comments;
    int? likes;
    int? dislikes;
    IArtist artist = target;
    String artistId = artist.getArtistId;
    String profileImagePath;
 
    IImage? pfp = await db.getArtistPFP(artistId: target.getArtistId);
    profileImagePath = pfp?.getImageFile?.path ?? "no image path";
    print('profile image path: $profileImagePath');
    print('Fetching GenericPost for artist ID: $artistId');

    List<String> ids = data["owners"]?.split(" ") ?? [];
    for(String id in ids){
      print('Owner ID: $id');
    }
    if(ids.isEmpty) throw Exception('no owners $ids');

    artists = {};
    artists.add(await Artist.artistFromDB(db, artistId));
    for(artist in artists){ 
    print('Artist added to post owners: $artist');
    }

    postId = data["postId"]!;
    print('Post ID: $postId');
    likes = int.parse(data["likes"] ?? "-1"); if (likes < 0) throw IllegalStateException();
    print('Likes: $likes');
    dislikes = int.parse(data["dislikes"] ?? "-1"); if (dislikes < 0) throw IllegalStateException();
    print('Dislikes: $dislikes');

    
    comments =  data["comments"]?.split(" ");
    for(String cur in comments!){
      print('Comment ID: $cur');
    }
   
    

    if(!checkNulls([postId, artists, likes, dislikes])) throw Exception('generic post null check failed');
    return GenericPost(postId, artists,  comments, likes, dislikes, profileImagePath);
  }

  static Future<List<IPost>> fromDB(DBI db, List<String> postIds, {required IArtist target}) async {
    // For each post id, fetch the post data & make the post object
    List<IPost> res = [];

    for(String curId in postIds) {
      final data = await FirebaseFirestore
      .instance
        .collection(FFDBICollections.posts.getPath)
          .doc(curId)
          .get()
          .then((doc) => doc.data()?.map((key, value) => MapEntry(key, value.toString())))
          .catchError((e) {
            print("error getting post data for post $curId: $e");
            return null;
          });
        
        print('Data for post $curId: $data');

      if(data == null) {
        print("No data found for post $curId");
        continue;
      }
      
      res.add(await genericPostFactory(db, data, target: target));
    }

    return res;
  }

  @override String          get getPostId   => _postId;
  @override Set<IArtist>    get getArtists  => _artists;
  @override List<String>     get getComments => _comments;
  @override int             get getLikes    => _likes;
  @override int             get getDislikes => _dislikes;

  @override
  set setArtists(Set<IArtist> artists) {
    if (artists.isEmpty) throw InvalidArgumentException();
    _artists.clear();
    _artists.addAll(artists);
  }

  @override
  set setComments(List<String> comments) {
    if (comments.isEmpty) throw InvalidArgumentException();
    _comments.clear();
    _comments.addAll(comments);
  }

  @override
  set setLikes(int likes) {
    if (likes < 0) throw InvalidArgumentException();
    _likes = likes;
  }

  @override
  set setDislikes(int dislikes) {
    if (dislikes < 0) throw InvalidArgumentException();
    _dislikes = dislikes;
  }

  @override
  set addArtists(Set<IArtist> artists) {
    if (artists.isEmpty) throw InvalidArgumentException();
    _artists.addAll(artists);
  }

  @override
  set addComments(List<String> comments) {
    if (comments.isEmpty) throw InvalidArgumentException();
    _comments.addAll(comments);
  }

  @override
  set addLikes(int likes) {
    if (likes < 0) throw InvalidArgumentException();
    _likes += likes;
  }

  @override
  set addDislikes(int dislikes) {
    if (dislikes < 0) throw InvalidArgumentException();
    _dislikes += dislikes;
  }

  @override
  set delArtists(Set<IArtist> artists) {
    if (artists.isEmpty) throw InvalidArgumentException();
    _artists.removeAll(artists);
  }

  @override
  set delComments(List<String> comments) {
    if (comments.isEmpty) throw InvalidArgumentException();
    for (String comment in comments) {
      _comments.remove(comment);
    }
  }

  @override
  set delLikes(int likes) {
    if (likes < 0) throw InvalidArgumentException();
    _likes = max(0, _likes - likes);
  }

  @override
  set delDislikes(int dislikes) {
    if (dislikes < 0) throw InvalidArgumentException();
    _dislikes = max(0, _dislikes - dislikes);
  }

  @override
  Future<Map<String, String>> formatForUpload() async {
    String owners = "";
    for(IArtist cur in getArtists) {
        owners += "${cur.getArtistId} ";
    }
    owners.trim();

    String comments = "";
    for(String cur in getComments) {
        comments += "$cur ";
    }
    comments.trim();

    return <String, String>{
        "owners": owners,
        "likes": "$getLikes",
        "dislikes": "$getDislikes",
        "comments": comments,
    };
  }
}
