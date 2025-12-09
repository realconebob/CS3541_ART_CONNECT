import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/views/chat_screen.dart';

class PickUserMessagePage extends StatefulWidget {
  const PickUserMessagePage({super.key});

  @override
  State<PickUserMessagePage> createState() => _PickUserMessagePageState();
}

class _PickUserMessagePageState extends State<PickUserMessagePage> {
  final TextEditingController _searchController = TextEditingController();
  final FlutterFireDBI _db = FlutterFireDBI.getInstance;

  List<QueryDocumentSnapshot> _allUsers = [];
  List<QueryDocumentSnapshot> _filteredUsers = [];
  bool _isSearching = false;

  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = FirebaseAuth.instance.currentUser!.uid;
    _loadAllUsers();
  }

  Future<void> _loadAllUsers() async {
    final snapshot =
        await FirebaseFirestore.instance.collection("artists").get();

    final users = snapshot.docs.where((doc) => doc.id != _currentUserId);

    setState(() {
      _allUsers = users.toList();
      _filteredUsers = _allUsers;
    });
  }

  Future<void> _searchUsers(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _filteredUsers = _allUsers;
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    final results = await _db.searchArtistsByName(query);

    // Map search results (Artist objects) back to Firestore docs
    final matchedIds = results.map((a) => a.getArtistId).toSet();

    setState(() {
      _filteredUsers = _allUsers.where((doc) => matchedIds.contains(doc.id)).toList();
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Start New Chat"),
      ),

      body: Column(
        children: [
          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              onChanged: _searchUsers,
              decoration: InputDecoration(
                hintText: "Search users by name",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ),

          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _filteredUsers.isEmpty
                    ? const Center(
                        child: Text("No matching users"),
                      )
                    : ListView.builder(
                        itemCount: _filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = _filteredUsers[index];
                          final data = user.data() as Map<String, dynamic>;
                          final username = data["username"] ?? data["email"] ?? "User";

                          return ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.person),
                            ),
                            title: Text(username),
                            onTap: () async {
                              final chatId = await _db.findOrCreateChat(
                                userAId: _currentUserId!,
                                userBId: user.id,
                              );

                              if (chatId == null) {
                                print("ERROR: chatId is null");
                                return;
                              }

                              if (!mounted) return;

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
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
