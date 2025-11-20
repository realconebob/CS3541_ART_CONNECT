import 'package:art_connect/views/auth_gate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:art_connect/views/settings_page.dart';
import 'package:flutter/material.dart';
import 'edit_profile_page.dart';
import 'package:art_connect/views/navbar.dart';
import 'package:art_connect/views/settings_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Account'), centerTitle: true, backgroundColor: Theme.of(context).colorScheme.inversePrimary,),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile avatar
            const CircleAvatar(
              radius: 60,
              backgroundColor: Color.fromARGB(187, 158, 230, 158),
              child: Icon(Icons.person, size: 60, color: Color.fromARGB(255, 0, 0, 0)),
            ),
            const SizedBox(height: 16),

            // Name
            const Text(
              'Artist Name Placeholder',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              
            ),
            const SizedBox(height: 8),

            // Bio
            const Text(
              'for a short artist bio placeholder.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Edit Profile button
           ElevatedButton.icon(
              onPressed: () {
                // --- USE PUSH ---
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EditProfilePage()),
                );
              },
              icon: const Icon(Icons.edit),
              label: const Text('Edit Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 40, 123, 40),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
            const SizedBox(height: 25),

          

            // mock stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                _ProfileStat(label: "Posts", value: "12"),
                _ProfileStat(label: "Followers", value: "120"),
                _ProfileStat(label: "Following", value: "85"),
              ],
            ),

              // Settings section
            Card(
              elevation: 3,
              child: ListTile(
                leading: const Icon(Icons.settings, color: Color.fromARGB(255, 19, 112, 41)),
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
      ),
      bottomNavigationBar: const Navbar(activePage: NavPage.profile),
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
