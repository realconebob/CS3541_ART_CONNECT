import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/interfaces/database_interface.dart';

class ChatScreen extends StatefulWidget {
  final String userName; // TEMP: using name until real userId is passed

  const ChatScreen({super.key, required this.userName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  
  final FlutterFireDBI _db = FlutterFireDBI.getInstance;

  late String currentUserId;
  late Future<String?> chatIdFuture;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _setupChat();
  }

  void _loadCurrentUser() {
    final user = FirebaseAuth.instance.currentUser;
    currentUserId = user?.uid ?? "unknown_user";
  }

  void _setupChat() {
    chatIdFuture = _db.findOrCreateChat(
      userAId: currentUserId,
      userBId: widget.userName, // placeholder until real userId is passed
    );
  }

  void sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();
    // Firestore messaging logic comes later
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text(widget.userName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Text(
                "Messages will appear here",
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: sendMessage,
                  icon: const Icon(Icons.send, color: Colors.deepPurple),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
