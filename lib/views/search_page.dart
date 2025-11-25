import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/models/security.dart';
import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    _loadCurrentUserAndFollowing();
  }

  Future<void> _loadCurrentUserAndFollowing() async {
    try {
       _currentUser = Security().getCurrentUser;
       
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
      // Search exactly what the user typed
      List<IArtist> results = await _dbi.searchArtistsByName(query);
      setState(() {
        _searchResults = results;
      });
      
      if (results.isEmpty && mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(
             content: Text("No results found."),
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
                hintText: 'Search by username...',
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

                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.grey,
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          title: Text(artist.getUsername),
                          trailing: SizedBox(
                            height: 32,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isFollowing ? Colors.grey[300] : Colors.deepPurple,
                                foregroundColor: isFollowing ? Colors.black : Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                              ),
                              onPressed: _currentUser == null ? null : () async {
                                // Toggle Logic
                                setState(() {
                                  if (isFollowing) {
                                    _myFollowingIds.remove(artist.getArtistId);
                                  } else {
                                    _myFollowingIds.add(artist.getArtistId);
                                  }
                                });

                                bool success;
                                if (isFollowing) {
                                  success = await _dbi.removeFollowing([artist], target: _currentUser!);
                                } else {
                                  success = await _dbi.addFollowing([artist], target: _currentUser!);
                                }

                                if (!success) {
                                  // Revert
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