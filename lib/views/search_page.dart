import 'dart:io';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/models/security.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:flutter/material.dart';
import 'package:art_connect/models/artist.dart'; 

// Helper class for dummy image to satisfy non-nullable requirement in Artist
class _DummyImage implements IImage, DBIUploadable {
  @override String get getImageTitle => "";
  @override String get getImageDesc => "";
  @override String get getImageId => "";
  @override List<String> get getImageTags => [];
  @override Map<String, List<String>> get getImageMetadata => {};
  @override File? get getImageFile => null;

  @override set setImageTitle(String newTitle) {}
  @override set setImageDesc(String newDesc) {}
  @override set setImageTags(List<String> newTags) {}
  @override set setImageMetadata(Map<String, List<String>> newMetadata) {}
  @override set setImageFile(File imageFile) {}
  @override set addImageTags(List<String> tags) {}
  @override set delImageTags(List<String> tags) {}

  @override
  Future<Map<String, String>> formatForUpload() async {
    return {};
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final DBI _dbi = FlutterFireDBI.getInstance;
  
  List<IArtist> _searchResults = [];
  List<String> _myFollowingIds = [];
  bool _isLoading = false;
  IArtist? _currentUser;
  String? _currentUserId; 

  @override
  void initState() {
    super.initState();
    _loadCurrentUserAndFollowing();
  }

  Future<void> _loadCurrentUserAndFollowing() async {
    try {
       final authUser = FirebaseAuth.instance.currentUser;
       if (authUser == null) return;
       _currentUserId = authUser.uid;

       // Get or create a valid user object
       _currentUser = Security().getCurrentUser;
       if (_currentUser == null) {
           try {
             // Create a valid object with ID so we can call getFollowing
             _currentUser = Artist(authUser.uid, "", "", _DummyImage()); 
           } catch (e) {
             print("Error creating shell user: $e");
           }
       }
       
       // Load Following List
       if (_currentUser != null) {
          List<IArtist>? following = await _dbi.getFollowing(target: _currentUser!);
          if (following != null) {
            setState(() {
              _myFollowingIds = following.map((a) => a.getArtistId).toList();
            });
          }
       }
    } catch (e) {
      print("Error loading following list: $e");
    }
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Search users
      List<IArtist> results = await _dbi.searchArtistsByName(query);
      setState(() {
        _searchResults = results;
      });
      
      if (results.isEmpty && mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(
             content: Text("No results found. Check spelling and case."),
             duration: Duration(seconds: 2),
           )
         );
      }
    } catch (e) {
      print("Search error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Search failed: $e")));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Artists')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _performSearch(),
              decoration: InputDecoration(
                hintText: 'Search by exact username...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _performSearch,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade200,
                contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
              ),
            ),
          ),
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator()) 
              : _searchResults.isEmpty 
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.search_off, size: 48, color: Colors.grey),
                          SizedBox(height: 16),
                          Text('No artists found.', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ) 
                  : ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final artist = _searchResults[index];
                        final isFollowing = _myFollowingIds.contains(artist.getArtistId);
                        final isMe = artist.getArtistId == _currentUserId;

                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.grey,
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          title: Text(artist.getUsername),
                          trailing: isMe 
                            ? null 
                            : SizedBox(
                                height: 32,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isFollowing ? Colors.grey[300] : Colors.deepPurple,
                                    foregroundColor: isFollowing ? Colors.black : Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                  ),
                                  onPressed: _currentUser == null ? null : () async {
                                    // 1. Optimistic UI Update
                                    setState(() {
                                      if (isFollowing) {
                                        _myFollowingIds.remove(artist.getArtistId);
                                      } else {
                                        _myFollowingIds.add(artist.getArtistId);
                                      }
                                    });

                                    // 2. Update Database
                                    bool success;
                                    if (isFollowing) {
                                      success = await _dbi.removeFollowing([artist], target: _currentUser!);
                                    } else {
                                      success = await _dbi.addFollowing([artist], target: _currentUser!);
                                    }

                                    // 3. Revert if failed
                                    if (!success) {
                                      setState(() {
                                        if (isFollowing) {
                                          _myFollowingIds.add(artist.getArtistId);
                                        } else {
                                          _myFollowingIds.remove(artist.getArtistId);
                                        }
                                      });
                                      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Action failed")));
                                    }
                                  },
                                  child: Text(isFollowing ? 'Unfollow' : 'Follow'),
                                ),
                              ),
                          onTap: () {},
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}