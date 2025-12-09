import 'package:art_connect/views/auth_gate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:art_connect/views/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'edit_profile_page.dart';
import 'package:art_connect/views/navbar.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/models/artist.dart'; 
import 'package:art_connect/interfaces/image_interface.dart'; 
import 'dart:convert'; 
import 'dart:typed_data'; 

class ProfilePage extends StatefulWidget {
  //if null, shows logged in users profile
  final String? targetUserId;

  const ProfilePage({super.key, this.targetUserId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late String _userId;
  bool _isMe = false;

  @override
  void initState() {
    super.initState();
    _initializeUser();
  }

  void _initializeUser() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (widget.targetUserId != null) {
      // viewing another profile
      _userId = widget.targetUserId!;
      _isMe = (currentUser != null && currentUser.uid == _userId);
    } else {
      // viewing my profile
      if (currentUser == null) {
        throw Exception("User is not logged in.");
      }
      _userId = currentUser.uid;
      _isMe = true;
    }
  }

  Future<Map<String, dynamic>?> _loadProfileData() async {
    final DBI dbi = FlutterFireDBI.getInstance;
    
    //basic info
    final info = await dbi.getArtistAssocInfo(artistId: _userId);
    
    //getprofile 
    IImage? pfp;
    try {
       pfp = await dbi.getArtistPFP(artistId: _userId);
    } catch (e) {
       print("Error fetching PFP: $e");
    }

    try {
      final postCountQuery = await FirebaseFirestore.instance
          .collection('posts')
          .where('ownerId', isEqualTo: _userId)
          .count()
          .get();
      
      final int realCount = postCountQuery.count ?? 0;

      if (info != null) {
        info['posts'] = List.filled(realCount, null);
      }
    } catch (e) {
      print("Error counting posts: $e");
    }
    
    if (info != null) {
       info['pfp_object'] = pfp;
    }

    return info;
  }

  Widget _buildPostsList(String userId, String type) {
    Query query;
    
    if (type == 'Event') {
      query = FirebaseFirestore.instance
          .collection('posts') 
          .where('ownerId', isEqualTo: userId)
          .where('postType', isEqualTo: 'Event');
    } else {
      query = FirebaseFirestore.instance
          .collection('posts') 
          .where('ownerId', isEqualTo: userId)
          .where('postType', isEqualTo: 'Artwork');
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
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

        if (type == 'Event') {
          return ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: const EdgeInsets.all(8.0),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
                elevation: 2,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12.0),
                  leading: const Icon(Icons.event, color: Colors.deepPurple, size: 32),
                  title: Text(data['title'] ?? 'Event', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Row(children: [const Icon(Icons.location_on, size: 14, color: Colors.grey), const SizedBox(width: 4), Text(data['location'] ?? 'No location')]),
                      const SizedBox(height: 4),
                      Text(data['eventType'] ?? 'Type not specified', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    ],
                  ),
                ),
              );
            },
          );
        } else {
          return GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 2, mainAxisSpacing: 2, childAspectRatio: 1.0),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
              Widget imageWidget;
              if (data['data'] != null && (data['data'] as String).isNotEmpty) {
                try {
                  Uint8List bytes = base64Decode(data['data']);
                  imageWidget = Image.memory(bytes, fit: BoxFit.cover);
                } catch (e) {
                  imageWidget = const Center(child: Icon(Icons.broken_image, color: Colors.grey));
                }
              } else {
                imageWidget = Container(color: Colors.grey[300], child: Center(child: Text(data['title'] ?? 'Post', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))));
              }
              return GestureDetector(onTap: () {}, child: imageWidget);
            },
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, 
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isMe ? 'My Account' : 'Artist Profile'), 
          centerTitle: true,
          //shows setting only im viewing MY profile page
          actions: _isMe ? [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsPage()),
                );
              },
            ),
          ] : [],
        ),
        body: FutureBuilder<Map<String, dynamic>?>(
          future: _loadProfileData(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return Center(child: Text("Error loading profile: ${snapshot.error}"));

            final data = snapshot.data;
            final String artistName = data?['username'] ?? 'Unknown Artist';
            final String bio = data?['biography'] ?? 'No bio available.';
            
            final List<dynamic> postsList = data?['posts'] ?? [];
            final List<dynamic> followersList = data?['followers'] ?? []; 
            final List<dynamic> followingList = data?['followed_users'] ?? [];
            final List<dynamic> categories = data?['art_categories'] ?? [];
            final IImage? pfp = data?['pfp_object'] as IImage?;

            return NestedScrollView(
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
                          
                          // Only show edit profile if its my profile
                          if (_isMe) ...[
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
                          ],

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
              body: TabBarView(
                children: [
                  // Use _userId me or searched user
                  _buildPostsList(_userId, 'Artwork'),
                  _buildPostsList(_userId, 'Event'),
                ],
              ),
            );
          },
        ),
        // Only show Navbar if it's ME 
        //no navbar and only back button for target profile id
        bottomNavigationBar: _isMe ? const Navbar(activePage: NavPage.profile) : null,
      ),
    );
  }

  Widget _buildCategoryChips(List<dynamic> categories) {
    if (categories.isEmpty) {
      return const Text("No art interests set.", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic));
    }
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      alignment: WrapAlignment.center,
      children: categories.map((category) => Chip(label: Text(category.toString()), backgroundColor: Colors.grey.shade200)).toList(),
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
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  _SliverAppBarDelegate(this._tabBar);
  @override double get minExtent => _tabBar.preferredSize.height;
  @override double get maxExtent => _tabBar.preferredSize.height;
  @override Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => Container(color: Colors.white, child: _tabBar);
  @override bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}


