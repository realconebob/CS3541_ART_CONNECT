import 'package:flutter/material.dart';
import 'post_card.dart';
import 'package:art_connect/views/navbar.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> _posts = [];
  bool _isLoadingMore = false;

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

  int _postsToLoad = 5;

  @override
  void initState() {
    super.initState();
    _loadMorePosts();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !_isLoadingMore) {
        _loadMorePosts();
      }
    });
  }

  void _loadMorePosts() async {
    setState(() => _isLoadingMore = true);

    await Future.delayed(const Duration(seconds: 1));

    int currentLength = _posts.length;
    int nextLength = currentLength + _postsToLoad;

    if (currentLength < _allPosts.length) {
      setState(() {
        _posts.addAll(
          _allPosts.sublist(
            currentLength,
            nextLength.clamp(0, _allPosts.length),
          ),
        );
      });
    }

    setState(() => _isLoadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home Feed")),
      body: ListView.builder(
        controller: _scrollController,
        itemCount: _posts.length + 1,
        itemBuilder: (context, index) {
          if (index == _posts.length) {
            return _isLoadingMore
                ? const Padding(
                    padding: EdgeInsetsGeometry.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : const SizedBox();
          }

          final post = _posts[index];
          return PostCard(
            profileImage: post['profileImage'],
            username: post['username'],
            postImage: post['postImage'],
            caption: post['caption'],
            likes: post['likes'],
            comments: post['comments'],
            dislikes: post['dislikes'],
          );
        },
      ),
      bottomNavigationBar: const Navbar(activePage: NavPage.home),
    );
  }
}
