import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';

class PostRepository {
  final DBI _dbi = FlutterFireDBI();

  Future<List<Map<String, dynamic>>> get allPosts async {
    List<String>? randomArtistIds = await _dbi.getRandomArtistIds(max: 10);
    Iterator<String> artistIdIterator = randomArtistIds!.iterator;
    List<IPost>? posts = await _dbi.getPosts(target: artistIdIterator.current as IArtist);
    Iterator<IPost> postIterator = posts!.iterator;
    List<IImage>? postImage = await _dbi.getImages(target: artistIdIterator.current as IArtist); // TODO: Replace someArtist with actual artist object
    print(posts);

    //things needed yet for posts: profileImage, username, postImage, caption.
    return posts.map((post) => { 
      'username': postIterator.current,
      'profileImage':postIterator.current,
      'postImage': postImage?.first,
      'comments': post.getComments.map((comment) => comment.getPostId).toList(),
      'likes': post.getLikes,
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