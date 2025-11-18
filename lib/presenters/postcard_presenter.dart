
import 'package:art_connect/models/post_repository.dart';
import 'package:flutter/foundation.dart';

class PostcardPresenter extends ChangeNotifier {
   final PostRepository _repository;
   final int _postsToLoad = 5;

   List<Map<String, dynamic>> _posts = [];
   bool _isLoadingMore = false;

   List<Map<String, dynamic>> get posts => _posts;
   bool get isLoadingMore => _isLoadingMore;

   PostcardPresenter(this._repository);

   Future<void> loadMorePosts() async{
    if (_isLoadingMore) return;

   _isLoadingMore = true;
    notifyListeners();

    final nextPosts = await _repository.fetchPosts(_posts.length, _postsToLoad);
    _posts.addAll(nextPosts);

    _isLoadingMore = false;
    notifyListeners();
   }

  bool get hasMorePosts => _posts.length < _repository.totalPosts;

   
}
