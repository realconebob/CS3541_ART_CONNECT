import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat_screen.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';

class PickUserMessagePage extends StatelessWidget {
  const PickUserMessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final currentUserId = currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Start New Chat"),
        backgroundColor: Colors.green,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("artists").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final authUser = FirebaseAuth.instance;
          final allUsers = authUser.currentUser == null
              ? []
              : snapshot.data!.docs;

          if (snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No profile data available.\nUsing email list instead.",
                textAlign: TextAlign.center,
              ),
            );
          }

          
          final users = snapshot.data!.docs.where(
            (doc) => doc.id != currentUserId,
          );

          if (users.isEmpty) {
            return const Center(child: Text("No users available"));
          }

          return ListView(
            children: users.map((user) {
              final data = user.data() as Map<String, dynamic>;

              
              final username = data["username"] ?? data["email"] ?? "User";
             

              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.person, color: Colors.white),
                ),

                title: Text(username),
            

                onTap: () async {
                  final db = FlutterFireDBI.getInstance;

                
                  final chatId = await db.findOrCreateChat(
                    userAId: currentUserId,
                    userBId: user.id,
                  );

                  if (chatId == null) {
                    print("ERROR: chatId is null");
                    return;
                  }

                  if (!context.mounted) return;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        chatId: chatId,
                        otherUserId: user.id,
                        username: username, 
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
