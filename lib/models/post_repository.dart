
class PostRepository {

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


  Future<List<Map<String, dynamic>>> fetchPosts(int start, int count) async{
    await Future.delayed(const Duration(seconds: 1));
    final end = (start + count).clamp(0, _allPosts.length);
    return _allPosts.sublist(start, end);
  }

  int get totalPosts => _allPosts.length;
}