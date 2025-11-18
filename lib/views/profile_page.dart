import 'package:art_connect/views/auth_gate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:art_connect/views/settings_page.dart';
import 'package:flutter/material.dart';
import 'edit_profile_page.dart';
import 'package:art_connect/views/navbar.dart';

// --- Import your Database and Artist files ---
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/models/artist.dart'; // We'll need this, or just the DBI

// 1. Converted to a StatefulWidget to load data
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // 2. This function will be called by our FutureBuilder
  Future<Map<String, dynamic>?> _loadProfileData() async {
    // Get the database instance
    final DBI dbi = FlutterFireDBI.getInstance;

    // Get the current user's ID
    final String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      throw Exception("User is not logged in.");
    }

    // Fetch the raw document data
    // This is the most efficient way to get all fields at once
    return await dbi.getArtistAssocInfo(artistId: userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Account'), centerTitle: true),
      // 3. Use a FutureBuilder to handle loading/error/data states
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _loadProfileData(),
        builder: (context, snapshot) {
          // --- Handle Loading State ---
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // --- Handle Error State ---
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Text("Error loading profile: ${snapshot.error}"),
            );
          }

          // --- Handle Data State ---
          final data = snapshot.data!;
          
          // Get all the data from the snapshot
          final String artistName = data['username'] ?? 'No Name';
          final String bio = data['biography'] ?? 'No Bio';
          
          // Get the lists for our stats
          final List<dynamic> postsList = data['posts'] ?? [];
          final List<dynamic> followersList = data['followers'] ?? []; // Assuming a 'followers' field
          final List<dynamic> followingList = data['followed_users'] ?? [];
          
          // 4. THIS IS YOUR NEW FEATURE
          // Get the art categories from the database
          final List<dynamic> categories = data['art_categories'] ?? [];

          // We now build the UI using real data
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile avatar
                const CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey,
                  child: Icon(Icons.person, size: 60, color: Colors.white),
                ),
                const SizedBox(height: 16),

                // Name (from DB)
                Text(
                  artistName,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                // Bio (from DB)
                Text(
                  bio.isEmpty ? "No bio set." : bio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
                
                // 5. NEW UI SECTION FOR ART CATEGORIES
                const SizedBox(height: 20),
                _buildCategoryChips(categories), // Call our new widget
                const SizedBox(height: 20),

                // Edit Profile button
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditProfilePage(
                          // --- THIS IS THE FIX ---
                          // Pass the artistName you already fetched
                          currentName: artistName, 
                          // ----------------------
                          currentBio: bio,
                          currentCategories: categories.cast<String>(),
                        ),
                      ),
                    );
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

                // mock stats (now from DB)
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

  // 6. NEW WIDGET to build the category chips
  Widget _buildCategoryChips(List<dynamic> categories) {
    if (categories.isEmpty) {
      return const Text(
        "No art interests set.",
        style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
      );
    }
    
    return Wrap(
      spacing: 8.0, // Gap between chips
      runSpacing: 4.0, // Gap between lines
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