import 'dart:convert';

import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/models/artist.dart';


class PostRepository {
  final DBI _dbi = FlutterFireDBI();
  late Artist _artist;
  


//test with fancy for loops 
// create a few new classes to handle artits, then posts information. 
  Future<List<Map<String, dynamic>>> get allPosts async {
    List<String>? randomArtistIds = await _dbi.getRandomArtistIds(max: 2);
    List<IPost> getPostId = [];

    for(String artistId in randomArtistIds!){
      print('Artist ID: $artistId');
     Map<String, dynamic>? dbres = await _dbi.getArtistAssocInfo(artistId: artistId);
     if(dbres == null){
      print('No data found for artist ID: $artistId');
      }else{
        print(  'Artist Data: $dbres');
      }
      IImage? pfp = await _dbi.getArtistPFP(artistId: artistId);
      if(pfp == null){
        print('No profile picture found for artist ID: $artistId');
      }else{
        print(  'Profile Picture ID: ${pfp.getImageId}');
        print('Profile Picture Title: ${pfp.getImageTitle}');
        print('Profile Picture Description: ${pfp.getImageDesc}');
        print('Profile Picture Tags: ${pfp.getImageTags}');
        print('Profile Picture File: ${pfp.getImageFile}');
      }

      Artist artistObjects = await Artist.artistFromDB(_dbi, artistId);
      print('artists object created $artistObjects');
      print('Artist ID: ${artistObjects.getArtistId}');
      print( 'Artist Username: ${artistObjects.getUsername}');
      print("Artist Biography: ${artistObjects.getBiography}");

     List<IPost>? _getPostId = await _dbi.getPosts(target: artistObjects);

     for(IPost post in _getPostId!){
      print('Post ID: ${post.getPostId}');
      print('profile image path: ${post.getArtists.first.getProfilePicture.getImageFile!.path}');
      print('Post Owners: ${post.getArtists.map((artist) => artist.getArtistId).join(', ')}');
      print('Post Comments: ${post.getComments}');
      print('Post Likes: ${post.getLikes}');
      print('Post Dislikes: ${post.getDislikes}');

     }

     if(_getPostId.isEmpty){
      print('No posts found for artist ID: $artistId');
  
     }
      getPostId.addAll(_getPostId);
    }
    for(var post in getPostId) {
      print('Aggregated Post ID: $post');
    }
    
    Base64Decoder decoder = Base64Decoder();
    String imageString = 'assets/images/placeholder_image.png';
    List<int> imageBytes = decoder.convert(base64Encode(imageString.codeUnits));
    
   int count = 0;
  
    //things needed yet for posts: profileImage, username, postImage, caption.
    return getPostId.map((post) => { 
      'profileImage': 'https://i.pravatar.cc/150?img=${count++}',
      'username': post.getArtists.map((artist) => artist.getArtistId).join(', '),
      'postImage': 'https://picsum.photos/400/250?image=${count++}',
      'likes': post.getLikes,
      'comments': post.getComments.toList(),
      'dislikes': post.getDislikes,
    }).toList();
    
     
  }

  Future<List<Map<String, dynamic>>> fetchPosts(int start, int count) async {
    await Future.delayed(const Duration(seconds: 1));
    final end = (start + count).clamp(0, (await allPosts).length);
    return (await allPosts).sublist(start, end);
  }
  get totalPosts async => (await allPosts).length;

  

 /*
  final List<Map<String, dynamic>> _allPosts = List.generate(
    50,
    (index) => {
      'profileImage': 'https://i.pravatar.cc/150?img=${index + 1}',
      'username': 'user_$index',
      'postImage': 'https://picsum.photos/400/250?image=${index + 10}',
      'caption': 'Post number: $index',
      'likes': (index * 3) + 1,
      'comments': (index % 5) + 1,
      'dislikes': (index * 3) + 1,
    },
  );
  */

 /*
  Future<List<Map<String, dynamic>>> fetchPosts(int start, int count) async{
    await Future.delayed(const Duration(seconds: 1));
    final end = (start + count).clamp(0, _allPosts.length);
    return _allPosts.sublist(start, end);
  }

  
  */

}