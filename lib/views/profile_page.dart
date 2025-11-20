import 'package:art_connect/views/auth_gate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:art_connect/views/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore
import 'edit_profile_page.dart';
import 'package:art_connect/views/navbar.dart';

// --- Import your Database and Artist files ---
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/models/artist.dart'; 
import 'package:art_connect/interfaces/image_interface.dart'; 

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<Map<String, dynamic>?> _loadProfileData() async {
    final DBI dbi = FlutterFireDBI.getInstance;
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw Exception("User is not logged in.");
    }

    final info = await dbi.getArtistAssocInfo(artistId: userId);
    
    IImage? pfp;
    try {
       pfp = await dbi.getArtistPFP(artistId: userId);
    } catch (e) {
       print("Error fetching PFP: $e");
    }
    
    if (info != null) {
       info['pfp_object'] = pfp;
    }

    return info;
  }

  // Helper to build a grid of posts/events
  Widget _buildPostsList(String userId, String type) {
    return StreamBuilder<QuerySnapshot>(
      // Query 'posts' collection where 'ownerId' is the user AND 'postType' matches
      stream: FirebaseFirestore.instance
          .collection('posts')
          .where('ownerId', isEqualTo: userId)
          .where('postType', isEqualTo: type) // 'Artwork' or 'Event'
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Something went wrong'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data!.docs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                'No ${type.toLowerCase()}s yet.',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(), // Disable grid scrolling, let parent scroll
          shrinkWrap: true, // Take up only needed space
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, // 3 items per row
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            
            // TODO: If you have image URLs in your posts, display them here.
            // For now, we'll show a placeholder color/icon.
            return Container(
              color: Colors.grey[300],
              child: Center(
                child: Text(
                    data['title'] ?? 'Post', 
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 10),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? userId = FirebaseAuth.instance.currentUser?.uid;

    return DefaultTabController( // 1. Add TabController
      length: 2, // Posts and Events
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Account'), 
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsPage()),
                );
              },
            ),
          ],
        ),
        body: FutureBuilder<Map<String, dynamic>?>(
          future: _loadProfileData(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text("Error loading profile: ${snapshot.error}"));
            }

            final data = snapshot.data;
            final String artistName = data?['username'] ?? 'New Artist';
            final String bio = data?['biography'] ?? 'Please update your profile!';
            final List<dynamic> postsList = data?['posts'] ?? [];
            final List<dynamic> followersList = data?['followers'] ?? []; 
            final List<dynamic> followingList = data?['followed_users'] ?? [];
            final List<dynamic> categories = data?['art_categories'] ?? [];
            final IImage? pfp = data?['pfp_object'] as IImage?;

            return NestedScrollView( // Use NestedScrollView for scrolling with tabs
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.grey,
                            backgroundImage: (pfp != null && pfp.getImageFile != null)
                                ? FileImage(pfp.getImageFile!)
                                : null,
                            child: (pfp == null || pfp.getImageFile == null)
                                ? const Icon(Icons.person, size: 60, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(height: 16),
                          Text(artistName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(bio, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.grey)),
                          const SizedBox(height: 20),
                          _buildCategoryChips(categories),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditProfilePage(
                                    currentName: artistName, 
                                    currentBio: bio,
                                    currentCategories: categories.cast<String>(),
                                  ),
                                ),
                              ).then((_) { setState(() {}); }); 
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit Profile'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurple,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _ProfileStat(label: "Posts", value: postsList.length.toString()),
                              _ProfileStat(label: "Followers", value: followersList.length.toString()),
                              _ProfileStat(label: "Following", value: followingList.length.toString()),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // 2. Add the TabBar here
                  SliverPersistentHeader(
                    delegate: _SliverAppBarDelegate(
                      const TabBar(
                        labelColor: Colors.deepPurple,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: Colors.deepPurple,
                        tabs: [
                          Tab(icon: Icon(Icons.grid_on), text: "Posts"),
                          Tab(icon: Icon(Icons.event), text: "Events"),
                        ],
                      ),
                    ),
                    pinned: true,
                  ),
                ];
              },
              // 3. The TabBarView is the body of the NestedScrollView
              body: TabBarView(
                children: [
                  userId != null ? _buildPostsList(userId, 'Artwork') : const Center(child: Text("Log in to see posts")),
                  userId != null ? _buildPostsList(userId, 'Event') : const Center(child: Text("Log in to see events")),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: const Navbar(activePage: NavPage.profile),
      ),
    );
  }

  Widget _buildCategoryChips(List<dynamic> categories) {
    if (categories.isEmpty) {
      return const Text(
        "No art interests set.",
        style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
      );
    }
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      alignment: WrapAlignment.center,
      children: categories.map((category) {
        return Chip(
          label: Text(category.toString()),
          backgroundColor: Colors.grey.shade200,
        );
      }).toList(),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}

// Helper class for the sticky TabBar
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white, // Background color for the sticky tab bar
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}