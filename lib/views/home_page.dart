import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'package:art_connect/models/post_repository.dart';
import 'package:art_connect/presenters/postcard_presenter.dart';
import 'post_card.dart';
=======
import 'package:art_connect/views/post_card.dart';
>>>>>>> 9d94be0a5be1381c6e9e49b1710302e8c0120a7b
import 'package:art_connect/views/navbar.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final ScrollController _scrollController = ScrollController();
  late final PostcardPresenter _presenter;

  @override
  void initState() {
    super.initState();
    _presenter = PostcardPresenter(PostRepository());

    _presenter.loadMorePosts();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !_presenter.isLoadingMore && _presenter.hasMorePosts) {
       _presenter.loadMorePosts();
      }
    });

    _presenter.addListener(() => setState(() {}));
  }

  @override
  void dispose(){
    _scrollController.dispose();
    _presenter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home Feed")),
      body: ListView.builder(
        controller: _scrollController,
        itemCount: _presenter.posts.length + 1,
        itemBuilder: (context, index) {
          if (index == _presenter.posts.length) {
            return _presenter.isLoadingMore
                ? const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : const SizedBox();
          }

          final post = _presenter.posts[index];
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
