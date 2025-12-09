
import 'package:art_connect/models/post_repository.dart';
import 'package:flutter/foundation.dart';

class PostcardPresenter extends ChangeNotifier {

  PostcardPresenter(this._repository);
   final PostRepository _repository;
   final int _postsToLoad = 5;
   bool _isLoadingMore = false;
   bool get isLoadingMore => _isLoadingMore;

   List<Map<String, dynamic>> _posts = [];
   List<Map<String, dynamic>> get posts => _posts;
   
   Future<void> loadMorePosts() async{
    if (_isLoadingMore) return;
   _isLoadingMore = true;
    notifyListeners();


    
    final nextPosts = await _repository.fetchPosts(_posts.length, _postsToLoad);
    if(nextPosts.isEmpty){
      print('No posts fetched in this load.');
    }
    for (var post in nextPosts) {
     print('Fetched post: $post');
    }
    _posts.addAll(nextPosts);
    if(_posts.isEmpty){
      print('No more posts to load.');
    }
    for (var post in _posts) {
        print('Loaded post: $post');
    }

    _isLoadingMore = false;
    notifyListeners();
   }

  bool get hasMorePosts => _posts.length < _repository.totalPosts;

}

