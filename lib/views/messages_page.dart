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

  Future<String> _getUsername(String uid) async {
    final snap = await FirebaseFirestore.instance
        .collection('artists')
        .doc(uid)
        .get();

    if (!snap.exists) return "Unknown";
    return snap.data()?['username'] ?? "Unknown";
  }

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
        //backgroundColor: Colors.green,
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

      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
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
        stream: FirebaseFirestore.instance
            .collection('chats')
            .where('users', arrayContains: currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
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

              final users = List<String>.from(data['users']);
              final otherUserId =
                  users.firstWhere((id) => id != currentUserId);

              final lastMessage = data['lastMessage'] ?? "No messages yet";

              return FutureBuilder<String>(
                future: _getUsername(otherUserId),
                builder: (context, usernameSnap) {
                  final username = usernameSnap.data ?? "Loading…";

                  return ListTile(
                    iconColor: Theme.of(context).colorScheme.inversePrimary,
                    
                    leading: const CircleAvatar(
                      
                      child: Icon(Icons.person, color: Colors.white),
                    ),

                    title: Text(
                      username,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    subtitle: Text(
                      lastMessage,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                     
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'delete') {
                            await _db.deleteChat(chatDoc.id);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete Chat'),
                          ),
                        ],
                      ),
                          

                     onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatScreen(
                            chatId: chatDoc.id,
                            otherUserId: otherUserId,
                            username: username,
                          ),
                        ),
                      );
                    },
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
