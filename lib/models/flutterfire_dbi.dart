import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/artist.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:art_connect/models/security.dart';
import 'package:art_connect/shared.dart';
import 'package:art_connect/models/generic_post.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

// Learn from my lesson kids: There's no reason the database interface should return fully formed objects. It should return some
// string that can be used in a factory to build objects for you, instead of bothering with this bs. Well, too late, we're far
// too far in the project's timeline to go back and fix it

// Note: Use the docs
// https://firebase.google.com/docs/firestore/manage-data/add-data

// Also, consult the datamodel doc
// https://docs.google.com/document/d/12sbR_rXreOJzgnJC3sL1T8m-IUHg-j98KGOZkxrmxI4/edit?usp=sharing

enum FFDBICollections {
  // DO NOT EVER EDIT THESE STRINGS. IT *WILL* BREAK THE DATABASE!
    // IN GENERAL, DO NOT EDIT STRINGS IN THIS FILE ONCE A COMMIT HAS BEEN MADE. IT WILL BREAK THINGS
  artists("artists"),
  images("images"),
  posts("posts");

  final String _path;
  const FFDBICollections(this._path);
  String get getPath => _path;
}

enum FFDBIFields {
  // DO NOT EVER EDIT THESE STRINGS. IT *WILL* BREAK THE DATABASE!
  // IN GENERAL, DO NOT EDIT STRINGS IN THIS FILE ONCE A COMMIT HAS BEEN MADE. IT WILL BREAK THINGS
  blockedUsers("blocked_users"),
  followedUsers("followed_users"),
  followers("followers"),
  posts("posts"),
  profilePicture("profile_picture"),
  images("images");

  final String _path;
  const FFDBIFields(this._path);
  String get getPath => _path;
}

class FlutterFireDBI implements DBI {
  static final FlutterFireDBI _instance = FlutterFireDBI._();
  final FirebaseFirestore _firebase;
  final Security _secgate;

  FlutterFireDBI._():
    _firebase = FirebaseFirestore.instance,
    _secgate = Security();

  factory FlutterFireDBI() {
    return _instance;
  }

  static FlutterFireDBI get getInstance => _instance;

  String _buildChatId(String userAId, String userBId) {
    final users = [userAId, userBId]..sort();
    return '${users[0]}_${users[1]}';
  }

  Future<String?> findOrCreateChat({
    required String userAId,
    required String userBId,
  }) async {
    try {
      final chatId = _buildChatId(userAId, userBId);
      final chatRef = _firebase.collection('chats').doc(chatId);
      return await chatRef
        .get()
        .then(
          (chatSnap) async {
            if(!chatSnap.exists) {
              await chatRef.set({
                'users': [userAId, userBId],
                'lastMessage': '',
                'lastTimeStamp': FieldValue.serverTimestamp(),
              });
            }

            return chatId;
          },
          onError: (e) => print('error in findOrCreateChat: $e')
        );

    // TODO: This block may now be redundant due to using .then(, onError:)
    } catch (e) {
      print('error in findOrCreateChat: $e');
      return null;
    }
  }

  Future<bool> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
  }) async {
    try {
      final trimmed = text.trim();
      if (trimmed.isEmpty) return false;

      final chatRef = _firebase.collection('chats').doc(chatId);
      final messagesRef = chatRef.collection('messages');

      await messagesRef.add({
        'senderId': senderId,
        'text': trimmed,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await chatRef.update({
        'lastMessage': trimmed,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('error sending message');
      return false;
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessagesStream(String chatId) {
    return _firebase
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getUserChatsStream(String userId) {
    return _firebase
        .collection('chats')
        .where('users', arrayContains: userId)
        .orderBy('lastTimeStamp', descending: true)
        .snapshots();
  }


    Future<bool> deleteChat(String chatId) async {
  try {
    final chatRef = _firebase.collection('chats').doc(chatId);
    final messagesRef = chatRef.collection('messages');

    final messages = await messagesRef.get();
    for (var msg in messages.docs) {
      await msg.reference.delete();
    }
    await chatRef.delete();

    return true;
  } catch (e) {
    print("Error deleting chat: $e");
    return false;
  }
}



  // search
  @override
  Future<List<IArtist>> searchArtistsByName(String query) async {
    if (query.isEmpty) return [];

    print("DEBUG: Searching for username starting with: $query");

    try {
      final querySnapshot = await _firebase
          .collection(FFDBICollections.artists.getPath)
          .where('username', isGreaterThanOrEqualTo: query)
          .where('username', isLessThan: '$query\uf8ff')
          .get();

      print("DEBUG: Found ${querySnapshot.docs.length} matching documents");

      List<IArtist> results = [];
      for (var doc in querySnapshot.docs) {

       if (_secgate.getCurrentUser != null && doc.id == _secgate.getCurrentUser!.getArtistId) continue;

        final data = doc.data();
        final stringData = data.map((key, value) => MapEntry(key, value.toString()));
        stringData['artistId'] = doc.id;

        try {
           results.add(await Artist.artistFactory(this, stringData));
        } catch (e) {
           print("Error creating artist object for search result ${doc.id}: $e");
        }
      }
      return results;
    } catch (e) {
      print("Search Error: $e");
      return [];
    }
  }

  // follow logic
  @override
  Future<bool> addBlocked(List<IArtist> toBlock, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;
    bool res = false;

    final DocumentReference doc = _firebase
      .collection(FFDBICollections.artists.getPath)
      .doc(target.getArtistId);

    res = await _firebase.runTransaction(
      (transaction) async {
        for(IArtist cur in toBlock) {
          transaction.set(
            doc,
            {
              FFDBIFields.blockedUsers.getPath:
                FieldValue.arrayUnion(
                  [cur.getArtistId]
                )
            },
            SetOptions(merge: true)
          );
        }

        return;
      }
    )
    .then(
      (val) {
        print("Successfully blocked specified users");
        return true;
      },
      onError: (e) => print("Could not block users: $e")
    );

    return res;
  }

  @override
  Future<bool> addFollowing(List<IArtist> toFollow, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;
    bool res = false;

    final DocumentReference doc = _firebase
      .collection(FFDBICollections.artists.getPath)
      .doc(target.getArtistId);

    res = await _firebase.runTransaction(
      (transaction) async {
        for(IArtist cur in toFollow) {
          transaction.set(
            doc,
            {
              FFDBIFields.followedUsers.getPath:
                FieldValue.arrayUnion(
                  [cur.getArtistId]
                )
            },
            SetOptions(merge: true)
          );
        }

        return;
      }
    )
    .then(
      (val) {
        print("Successfully followed specified users");
        return true;
      },
      onError: (e) => print("Could not block users: $e")
    );

    return res;
  }

@override
  Future<Map<String, dynamic>?> getArtistAssocInfo({required String artistId}) async {
    return await _firebase
      .collection(FFDBICollections.artists.getPath)
      .doc(artistId)
      .get()
      .then(
        (DocumentSnapshot doc) {
          return doc.data() as Map<String, dynamic>;
        },
        onError: (e) => "Could not get artist info: $e"
      );
  }

  @override
  Future<List<IArtist>?> getBlocked({required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return null;
    List<IArtist>? res = [];
    List<String> artistIds = await _firebase
      .collection(FFDBICollections.artists.getPath)
      .doc(target.getArtistId)
      .get()
      .then(
        (doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data[FFDBIFields.blockedUsers.getPath];
        },
        onError: (e) => print("Could not get blocked users: $e")
      );

    for(String curId in artistIds) {
      res.add(await Artist.artistFromDB(this, curId));
    }

    return res;
  }

  @override
  Future<List<IArtist>?> getFollowing({required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return null;

    List<IArtist> res = [];
    List<String> followedUsers = await _firebase
         .collection(FFDBICollections.artists.getPath)
         .doc(target.getArtistId)
         .get()
         .then(
            (DocumentSnapshot doc) async {
                final data = doc.data() as Map<String, dynamic>;
                return data[FFDBIFields.blockedUsers.getPath];
            }, onError: (e) => print("error getting doc: $e")
        );

    for(String curId in followedUsers) {
        res.add(await Artist.artistFromDB(this, curId));
    }

    return res;
  }

  @override
  Future<List<IImage>?> getImages({required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return null;

    Map<String, dynamic> data = await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId)
        .get()
        .then(
            (DocumentSnapshot doc) {
                return doc.data() as Map<String, dynamic>;
            },
            onError: (e) => print("error getting doc: $e")
        );

    return await ImageObject.imagesFromDB(this, data[FFDBIFields.images.getPath], target);
  }

 

  @override
  Future<List<IPost>?> getPosts({required IArtist target}) async {
   if (!_secgate.checkAuth(target)) return null;
    List<IPost>? res = [];

    List<String> postIds = await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId)
        .get()
        .then(
            (doc) async {
                final data = doc.data() as Map<String, dynamic>;
                String unsplit = data[FFDBIFields.posts.getPath] ?? "";
                return unsplit.trim().split(" ");
            },
            onError: (e) => print("Could not get posts from \"${target.getArtistId}\": $e")
        );
        for(String curId in postIds) {
      print('Post ID: $curId');
        }

    res.addAll(await GenericPost.fromDB(this, postIds, target: target));
    return res;
  }

  @override
  Future<List<String>?> getRandomArtistIds({required int max}) async {
    if(max <= 0) return null;

    List<String> res = [];

    QuerySnapshot<Map<String, dynamic>> querySnapshot = await _firebase
        .collection(FFDBICollections.artists.getPath)
        .get()
        .then(
            (querySnapshot) {
                return querySnapshot;
            },
            onError: (e) {
              print("Error getting artist ids: $e");
              return null;
            }
        );

    for(var docSnapshot in querySnapshot.docs) {
        res.add(docSnapshot.id);
    }

    return res.take(max).toList();
  }

  @override
  Future<bool> removeBlocked(List<IArtist> toUnblock, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    final DocumentReference doc = _firebase
      .collection(FFDBICollections.artists.getPath)
      .doc(target.getArtistId);

    res = await _firebase.runTransaction(
      (transaction) async {
        for(IArtist cur in toUnblock) {
          transaction.set(
            doc,
            {
              FFDBIFields.blockedUsers.getPath:
                FieldValue.arrayRemove(
                  [cur.getArtistId]
                )
            },
            SetOptions(merge: true)
          );
        }
      }
    )
    .then(
      (val) {
        print("Successufly removed specified users from blocklist");
        return true;
      },
      onError: (e) => print("Could not remove users from blocklist: $e")
    );

    return res;
  }

  @override
  Future<bool> removeFollowing(List<IArtist> toUnfollow, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    final DocumentReference doc = _firebase
      .collection(FFDBICollections.artists.getPath)
      .doc(target.getArtistId);

    res = await _firebase.runTransaction(
      (transaction) async {
        for(IArtist cur in toUnfollow) {
          transaction.set(
            doc,
            {
              FFDBIFields.followedUsers.getPath:
                FieldValue.arrayRemove(
                  [cur.getArtistId]
                )
            },
            SetOptions(merge: true)
          );
        }
      }
    )
    .then(
      (val) {
        print("Successufly removed specified users from followlist");
        return true;
      },
      onError: (e) => print("Could not remove users from followlist: $e")
    );

    return res;
  }

  @override
  Future<bool> removeImages(List<IImage> toRemove, {required IArtist target}) async {
    bool res = false;
    List<DocumentReference> docs = [];

    for(IImage cur in toRemove) {
      docs.add(
        _firebase
          .collection(FFDBICollections.images.getPath)
          .doc(cur.getImageId)
      );
    }

    res = await _firebase.runTransaction(
      (transaction) async {
        for(DocumentReference doc in docs) {
          final snapshot = await transaction.get(doc);
          final List<String> owners = snapshot.get("owners");
          if(!owners.contains(target.getArtistId)) return; // Early return if the image isn't owned by the artist

          transaction.set(doc, {}); // Clear the image data (Possibly redundant)
          transaction.delete(doc);  // Delete the doc
        }
      })
      .then(
        (val) {
          print("Successfully deleted specified images");
          return true;
        },
        onError: (e) => print("Could not run transaction: $e")
      );

    return res;
  }

  @override
  Future<bool> removePosts(List<IPost> toRemove, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    List<DocumentReference> docs = [];

    for(IPost cur in toRemove) {
      docs.add(
        _firebase
          .collection(FFDBICollections.posts.getPath)
          .doc(cur.getPostId)
      );
    }

    res = await _firebase.runTransaction(
      (transaction) async {
        for(DocumentReference doc in docs) {
          final snapshot = await transaction.get(doc);
          final List<String> owners = snapshot.get("owners");
          if(!owners.contains(target.getArtistId)) return; // Early return if the image isn't owned by the artist

          transaction.set(doc, {}); // Clear the image data (Possibly redundant)
          transaction.delete(doc);  // Delete the doc
        }
      })
      .then(
        (val) {
          print("Successfully deleted specified posts");
          return true;
        },
        onError: (e) => print("Could not run transaction: $e")
      );

    return res;
  }

  @override
  Future<bool> uploadImages(List<IImage> toAdd, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    List<DocumentReference> docs = [];

    for(IImage cur in toAdd) {
        docs.add(
            _firebase
            .collection(FFDBICollections.images.getPath)
            .doc(cur.getImageId)
        );
    }

    if(toAdd.length != docs.length) throw IllegalStateException();

    res = await _firebase.runTransaction(
      (transaction) async {
        for(int i = 0; i < docs.length; i++) {
            transaction.set(docs[i], toAdd[i].formatForUpload(), SetOptions(merge: true));
        }
        return;
      }
    )
    .then(
      (val) {
        print("Successfully uploaded images");
        return true;
      },
      onError: (e) => print("Could not upload images: $e")
    );

    return res;
  }

  @override
  Future<bool> uploadPosts(List<IPost> toAdd, {required IArtist target}) async {
    if (!_secgate.checkAuth(target)) return false;

    bool res = false;
    List<DocumentReference> docs = [];

    for(IPost cur in toAdd) {
        docs.add(
            _firebase
            .collection(FFDBICollections.posts.getPath)
            .doc(cur.getPostId)
        );
    }

    if(toAdd.length != docs.length) throw IllegalStateException();

    res = await _firebase.runTransaction(
      (transaction) async {
        for(int i = 0; i < docs.length; i++) {
          transaction.set(docs[i], await toAdd[i].formatForUpload(), SetOptions(merge: true));
        }
        return;
      }
    )
    .then(
      (val) {
        print("Successfully uploaded posts");
        return true;
      },
      onError: (e) => print("Could not upload posts: $e")
    );

    return res;
  }

  @override
  Future<List<Map<String, String>>?> getImageDataById(List<String> imageIds, {required IArtist target}) async {
    if(!_secgate.checkAuth(target)) return null;

    List<Map<String, String>> res = [];

    for(String curId in imageIds) {
        final data = await _firebase
            .collection(FFDBICollections.images.getPath)
            .doc(curId)
            .get()
            .then(
                (doc) {
                    // Need to process the data into something the image factory can deal with, should be relatively easy
                    return doc.data() as Map<String, dynamic>;
                },
                onError: (e) => print("Could not get image \"$curId\": $e")
            );

        Map<String, String?> toAdd = {};

        String tagString = "";
        List<String>? tags = data["tags"];
        if(tags == null) {
            return null;
        }

        for(String tag in tags) {
            tagString += tag;
        }

        toAdd["title"] = data["title"];
        toAdd["description"] = data["description"];
        toAdd["id"] = data["id"];
        toAdd["data"] = data["data"];
        toAdd["tags"] = tagString;

        if(!checkNulls([toAdd, toAdd["title"], toAdd["description"], toAdd["id"], toAdd["data"], toAdd["tags"]])) return null;
        res.add(toAdd as Map<String, String>);
    }

    return res;
  }

  //Implemented, but not tested. Duplicated a lot of code from getImages, so check code there if this fails
  @override
  Future<IImage?> getArtistPFP({required String artistId}) async {
    IImage? res;
    String imageId = await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(artistId)
        .get()
        .then(
            (DocumentSnapshot doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data[FFDBIFields.profilePicture.getPath] ?? "";
            },
            onError: (e) => print("error getting pfp: $e")
        );

    if(imageId.isEmpty) return ImageObject.placeholder();


    res = (await ImageObject.imagesFromDB(this, [imageId], await Artist.artistFromDB(this, artistId)))[0];

    return res;
  }

  @override
  Future<List<String>?> getPostIdsByArtist({required IArtist target}) async {
    if(!_secgate.checkAuth(target)) return null;
    return await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId)
        .get()
        .then(
            (doc) {
                final data = doc.data();
                if(data == null) return null;

                String posts = data["posts"];
                return posts.trim().split(" ");
            },
            onError: (e) => print("Could not fetch postIds from artist \"${target.getArtistId}\"")
        );
  }
}
