import 'package:flutter/material.dart';


class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});


@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('My Profile'),
      centerTitle: true,
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Profile avatar
          const CircleAvatar(
            radius: 60, // larger size
            backgroundColor: Colors.grey,
            child: Icon(Icons.person, size: 60, color: Colors.white),
          ),
          const SizedBox(height: 20),

          // Artist name
          const Text(
            'Artist Name Placeholder',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),

          // Profile details
          const Text(
            'Profile details placeholder',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 25),

          // Direct messages section
          Card(
            elevation: 3,
            child: ListTile(
              leading: const Icon(Icons.message_rounded, color: Colors.deepPurple),
              title: const Text('Direct Messages'),
              subtitle: const Text('Placeholder for user DMs'),
              onTap: () {
                // TODO: navigate to messages page once implemented
              },
            ),
          ),
          const SizedBox(height: 15),

          // History section
          Card(
            elevation: 3,
            child: ListTile(
              leading: const Icon(Icons.history, color: Colors.deepPurple),
              title: const Text('History'),
              subtitle: const Text('Placeholder for user’s art history'),
              onTap: () {
                // TODO: navigate to history page once implemented
              },
            ),
          ),
        ],
      ),
    ),
  );
}
}