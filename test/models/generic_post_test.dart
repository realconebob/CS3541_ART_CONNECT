import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/models/artist.dart';
import 'package:art_connect/models/generic_post.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:flutter_test/flutter_test.dart';


void main() {
  group('Generic Post', () {
    IArtist artist1 = Artist("artist1", "testing guy 1", "We do a little testing", ImageObject.placeholder());
    IArtist artist2 = Artist("artist2", "testing guy 2", "We do a bit testing", ImageObject.placeholder());
    IArtist artist3 = Artist("artist3", "testing guy 3", "We do a lot of testing", ImageObject.placeholder());

    GenericPost comment1 =  GenericPost("comment1", "artist1", "test comment1", "cool art", "TESTING_COMMENT", {artist1}, [], 0, 0);
    GenericPost comment2 =  GenericPost("comment2", "artist2", "test comment2", "uncool art", "TESTING_COMMENT", {artist2}, [], 0, 0);
    GenericPost comment3 =  GenericPost("comment3", "artist3", "test comment3", "art", "TESTING_COMMENT", {artist3}, [], 0, 0);

    GenericPost post = GenericPost("postid", "owner", "test post", "test desc", "TESTING_POST", {artist1, artist2}, [comment1], 10, 10);

    test("Simple getters", () async {
      expect(post.getPostId, "postid");
      expect(post.getArtists, {artist1, artist2});
      expect(post.getComments, [comment1]);
      expect(post.getLikes, 10);
      expect(post.getDislikes, 10);
    });

    test("Simple setters", () async {
      post.setArtists = {artist3};
      expect(post.getArtists, {artist3});
      post.addArtists = {artist1};
      expect(post.getArtists, {artist3, artist1});
      post.delArtists = {artist3};
      expect(post.getArtists, {artist1});

      post.setComments = [comment1, comment3];
      expect(post.getComments, [comment1, comment3]);
      post.addComments = [comment2];
      expect(post.getComments, [comment1, comment3, comment2]);
      post.delComments = [comment1];
      expect(post.getComments, [comment3, comment2]);

      post.setLikes = 11;
      expect(post.getLikes, 11);
      post.addLikes = 2;
      expect(post.getLikes, 13);
      post.delLikes = 5;
      expect(post.getLikes, 8);

      post.setDislikes = 11;
      expect(post.getDislikes, 11);
      post.addDislikes = 2;
      expect(post.getDislikes, 13);
      post.delDislikes = 5;
      expect(post.getDislikes, 8);
    });

    test("GenericPost.fromDB", () async {});

    test("GenericPost Factory",() async {

    });
  });
}

/*

class GenericPost implements IPost, DBIUploadable {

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
 */