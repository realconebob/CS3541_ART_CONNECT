import 'package:art_connect/views/auth_gate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:art_connect/views/settings_page.dart';
import 'package:flutter/material.dart';
import 'edit_profile_page.dart';
import 'package:art_connect/views/navbar.dart';

// --- Import your Database and Artist files ---
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/models/artist.dart'; 
import 'package:art_connect/interfaces/image_interface.dart'; // Import IImage for PFP

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Fetch profile data AND PFP
  Future<Map<String, dynamic>?> _loadProfileData() async {
    final DBI dbi = FlutterFireDBI.getInstance;
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw Exception("User is not logged in.");
    }

    // 1. Get Basic Info
    final info = await dbi.getArtistAssocInfo(artistId: userId);
    
    // 2. Get Profile Picture (if it exists)
    IImage? pfp;
    try {
       pfp = await dbi.getArtistPFP(artistId: userId);
    } catch (e) {
       print("Error fetching PFP: $e");
    }
    
    if (info != null) {
       // Store the PFP object in the map to pass it to the builder
       info['pfp_object'] = pfp;
    }

    return info;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Account'), centerTitle: true),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _loadProfileData(),
        builder: (context, snapshot) {
          // --- Handle Loading State ---
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // --- Handle Error State ---
          if (snapshot.hasError) {
            return Center(
              child: Text("Error loading profile: ${snapshot.error}"),
            );
          }

          // Handle Data State
          final data = snapshot.data;
          
          final String artistName = data?['username'] ?? 'New Artist';
          final String bio = data?['biography'] ?? 'Please update your profile!';
          
          final List<dynamic> postsList = data?['posts'] ?? [];
          final List<dynamic> followersList = data?['followers'] ?? []; 
          final List<dynamic> followingList = data?['followed_users'] ?? [];
          
          final List<dynamic> categories = data?['art_categories'] ?? [];
          
          // Extract PFP object
          final IImage? pfp = data?['pfp_object'] as IImage?;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile avatar
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey,
                  // Use FileImage if pfp exists and has a file, otherwise use placeholder
                  backgroundImage: (pfp != null && pfp.getImageFile != null)
                      ? FileImage(pfp.getImageFile!)
                      : null,
                  child: (pfp == null || pfp.getImageFile == null)
                      ? const Icon(Icons.person, size: 60, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 16),

                // Name
                Text(
                  artistName,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                // Bio
                Text(
                  bio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                
                // Art Categories
                const SizedBox(height: 20),
                _buildCategoryChips(categories),
                const SizedBox(height: 20),

                // Edit Profile button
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
                    ).then((_) {
                        // This is crucial! It refreshes the profile page when you come back
                        // from editing, so your new photo shows up immediately.
                        setState(() {}); 
                    }); 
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

                // Stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ProfileStat(label: "Posts", value: postsList.length.toString()),
                    _ProfileStat(label: "Followers", value: followersList.length.toString()),
                    _ProfileStat(label: "Following", value: followingList.length.toString()),
                  ],
                ),

                // Settings section
                Card(
                  elevation: 3,
                  child: ListTile(
                    leading: const Icon(Icons.settings, color: Colors.deepPurple),
                    title: const Text('Account Settings'),
                    subtitle: const Text('Manage preferences and privacy'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SettingsPage()),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 25),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const Navbar(activePage: NavPage.profile),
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
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}