import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/interfaces/post_interface.dart';
import 'package:art_connect/models/artist.dart';
import 'package:art_connect/models/security.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:art_connect/shared.dart';
import 'package:art_connect/models/generic_post.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum FFDBICollections {
  artists("artists"),
  images("images"),
  posts("posts");

  final String _path;
  const FFDBICollections(this._path);
  String get getPath => _path;
}

enum FFDBIFields {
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

  FlutterFireDBI._()
      : _firebase = FirebaseFirestore.instance,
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
      final chatSnap = await chatRef.get();

      if (!chatSnap.exists) {
        await chatRef.set({
          'users': [userAId, userBId],
          'lastMessage': '',
          'lastTimeStamp': FieldValue.serverTimestamp(),
        });
      }
      return chatId;
    } catch (e) {
      print('error in findOrCreateChat');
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
  Future<bool> addFollowing(List<IArtist> toFollow, {required IArtist target}) async {
    bool res = false;
    final currentUserId = target.getArtistId;

    await _firebase.runTransaction((transaction) async {
      final myDocRef = _firebase.collection(FFDBICollections.artists.getPath).doc(currentUserId);
      
      for (IArtist artistToFollow in toFollow) {
        transaction.set(
            myDocRef,
            {
              FFDBIFields.followedUsers.getPath:
                  FieldValue.arrayUnion([artistToFollow.getArtistId])
            },
            SetOptions(merge: true));

        final otherDocRef = _firebase.collection(FFDBICollections.artists.getPath).doc(artistToFollow.getArtistId);
        transaction.set(
            otherDocRef,
            {
              'followers': FieldValue.arrayUnion([currentUserId])
            },
            SetOptions(merge: true));
      }
    }).then((val) {
      res = true;
      print("Followed Selected user");
    }, onError: (e) => print("Error following: $e"));

    return res;
  }

  @override
  Future<bool> removeFollowing(List<IArtist> toUnfollow, {required IArtist target}) async {
    bool res = false;
    final currentUserId = target.getArtistId;

    await _firebase.runTransaction((transaction) async {
      final myDocRef = _firebase.collection(FFDBICollections.artists.getPath).doc(currentUserId);

      for (IArtist artistToUnfollow in toUnfollow) {
        transaction.set(
            myDocRef,
            {
              FFDBIFields.followedUsers.getPath:
                  FieldValue.arrayRemove([artistToUnfollow.getArtistId])
            },
            SetOptions(merge: true));

        final otherDocRef = _firebase.collection(FFDBICollections.artists.getPath).doc(artistToUnfollow.getArtistId);
        transaction.set(
            otherDocRef,
            {
              'followers': FieldValue.arrayRemove([currentUserId])
            },
            SetOptions(merge: true));
      }
    }).then((val) {
      res = true;
      print("Unfollowed user");
    }, onError: (e) => print("Error unfollowing: $e"));

    return res;
  }

  @override
  Future<bool> addBlocked(List<IArtist> toBlock, {required IArtist target}) async {
    bool res = false;
    final DocumentReference doc = _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId);

    await _firebase.runTransaction((transaction) async {
      for (IArtist cur in toBlock) {
        transaction.set(
            doc,
            {
              FFDBIFields.blockedUsers.getPath:
                  FieldValue.arrayUnion([cur.getArtistId])
            },
            SetOptions(merge: true));
      }
    }).then((val) {
      res = true;
    }, onError: (e) => print("Could not block users: $e"));
    return res;
  }

  @override
  Future<Map<String, dynamic>?> getArtistAssocInfo({required String artistId}) async {
    Map<String, dynamic>? res;
    await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(artistId)
        .get()
        .then((doc) {
      if (doc.exists && doc.data() != null) res = doc.data() as Map<String, dynamic>;
    }, onError: (e) => res = null);
    return res;
  }

  @override
  Future<List<IArtist>?> getBlocked({required IArtist target}) async {
    List<IArtist>? res = [];
    List<String> artistIds = [];
    await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId)
        .get()
        .then((doc) {
      if (!doc.exists) return;
      final data = doc.data() as Map<String, dynamic>;
      artistIds = List<String>.from(data[FFDBIFields.blockedUsers.getPath] ?? []);
    }, onError: (e) => print("Could not get blocked users: $e"));
    for (String curId in artistIds) {
      res.add(await Artist.artistFromDB(this, curId));
    }
    return res;
  }

  @override
  Future<List<IArtist>?> getFollowing({required IArtist target}) async {
    List<IArtist> res = [];
    List<String> artistIds = [];
    await _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId)
        .get()
        .then((DocumentSnapshot doc) {
      if (!doc.exists) return;
      final data = doc.data() as Map<String, dynamic>;
      artistIds = List<String>.from(data[FFDBIFields.followedUsers.getPath] ?? []);
    }, onError: (e) => print("error getting doc: $e"));
    for (String curId in artistIds) {
      res.add(await Artist.artistFromDB(this, curId));
    }
    return res;
  }

  @override
  Future<List<IImage>?> getImages({required IArtist target}) async {
    List<IImage> res = [];
    try {
      final querySnapshot = await _firebase
          .collection(FFDBICollections.images.getPath)
          .where('owners', arrayContains: target.getArtistId)
          .get();

      for (var doc in querySnapshot.docs) {
        final dynamicData = doc.data();
        final stringData = dynamicData.map((key, value) => MapEntry(key, value.toString()));
        res.add(await ImageObject.imageObjectFactory(stringData));
      }
    } catch (e) {
      print("Error getting images: $e");
      return null;
    }
    return res;
  }

  @override
  Future<List<IPost>?> getPosts({required IArtist target}) async {
    return [];
  }

  @override
  Future<List<String>?> getRandomArtistIds({required int max}) async {
    return [];
  }

  @override
  Future<bool> modifyAssocData(String key, data, {required IArtist target}) async {
    throw UnimplementedError();
  }

  @override
  Future<bool> removeBlocked(List<IArtist> toUnblock, {required IArtist target}) async {
    bool res = false;
    final DocumentReference doc = _firebase
        .collection(FFDBICollections.artists.getPath)
        .doc(target.getArtistId);
    await _firebase.runTransaction((transaction) async {
      for (IArtist cur in toUnblock) {
        transaction.set(
            doc,
            {
              FFDBIFields.blockedUsers.getPath:
                  FieldValue.arrayRemove([cur.getArtistId])
            },
            SetOptions(merge: true));
      }
    }).then((val) => res = true, onError: (e) => print("Could not remove users from blocklist: $e"));
    return res;
  }

  @override
  Future<bool> removeImages(List<IImage> toRemove, {required IArtist target}) async {
    return true;
  }

  @override
  Future<bool> removePosts(List<IPost> toRemove, {required IArtist target}) async {
    return false;
  }

  @override
  Future<bool> uploadImages(List<IImage> toAdd, {required IArtist target}) async {
    bool res = false;
    try {
      for (IImage cur in toAdd) {
        final DocumentReference doc = _firebase
            .collection(FFDBICollections.images.getPath)
            .doc(cur.getImageId);
        Map<String, dynamic> data = await (cur as DBIUploadable).formatForUpload();
        Map<String, dynamic> uploadData = Map<String, dynamic>.from(data);
        uploadData['owners'] = FieldValue.arrayUnion([target.getArtistId]);
        await doc.set(uploadData, SetOptions(merge: true));
      }
      res = true;
    } catch (e) {
      print("Could not upload images: $e");
      throw e;
    }
    return res;
  }

  @override
  Future<bool> uploadPosts(List<IPost> toAdd, {required IArtist target}) async {
    return false;
  }

  @override
  Future<List<Map<String, String>>?> getImageDataById(List<String> imageIds, {required IArtist target}) async {
    if (imageIds.isEmpty) return [];
    List<Map<String, String>> res = [];
    try {
      final querySnapshot = await _firebase
          .collection(FFDBICollections.images.getPath)
          .where(FieldPath.documentId, whereIn: imageIds)
          .get();
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        res.add(data.map((key, value) => MapEntry(key, value.toString())));
      }
    } catch (e) {
      return null;
    }
    return res;
  }

  @override
  Future<IImage?> getArtistPFP({required String artistId}) async {
    try {
      final artistDoc = await _firebase
          .collection(FFDBICollections.artists.getPath)
          .doc(artistId)
          .get();
      if (!artistDoc.exists) return null;
      String? pfpId = artistDoc.data()?['pfp_id'];
      if (pfpId == null) return null;
      final imgDoc = await _firebase
          .collection(FFDBICollections.images.getPath)
          .doc(pfpId)
          .get();
      if (!imgDoc.exists) return null;
      final data = imgDoc.data()!.map((key, value) => MapEntry(key, value.toString()));
      return await ImageObject.imageObjectFactory(data);
    } catch (e) {
      return null;
    }
  }
  
  Future<List<String>?> getPostIdsByArtist(List<String> postIds, {required IArtist target}) async {
    return [];
  }
}