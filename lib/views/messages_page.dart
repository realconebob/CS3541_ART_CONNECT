import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'pick_user_message.dart';
import 'chat_screen.dart';
import 'navbar.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FlutterFireDBI _db = FlutterFireDBI.getInstance;

  @override
  Widget build(BuildContext context) {
    final currentUserId = _auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Messages',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.green,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PickUserMessagePage()),
              );
            },
          ),
        ],
      ),

      backgroundColor: Colors.white,

      floatingActionButton: FloatingActionButton(
  backgroundColor: Colors.green,
  child: const Icon(Icons.add, color: Colors.white),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PickUserMessagePage(),
      ),
    );
  },
),


      body: StreamBuilder<QuerySnapshot>(
        stream: _db.getUserChatsStream(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No messages yet",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }

          final chats = snapshot.data!.docs;

          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chatDoc = chats[index];

              final data = chatDoc.data() as Map<String, dynamic>;

              final members = List<String>.from(data['members']);

              final otherUserId =
                  members.firstWhere((id) => id != currentUserId);

              final lastMessage = data['lastMessage'] ?? '';

              // TEMP name
              final otherUsername = "User";

              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.person, color: Colors.white),
                ),

                title: Text(
                  otherUsername,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                subtitle: Text(
                  lastMessage.isEmpty ? "No messages yet" : lastMessage,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[600]),
                ),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(
                        chatId: chatDoc.id,
                        otherUserId: otherUserId,
                        username: otherUsername,  // 👈 REQUIRED
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),

      bottomNavigationBar: const Navbar(activePage: NavPage.messages),
    );
  }
}
