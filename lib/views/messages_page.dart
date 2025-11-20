import 'package:flutter/material.dart';
import 'chat_screen.dart';
import 'navbar.dart';

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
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
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // maybe placeholder for future search bar?
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              enabled: false,
              decoration: InputDecoration(
                hintText: 'Search for users (coming soon)',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
          // Temporary list of mock conversations
          Expanded(
            child: ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    child: Text(
                      'U${index + 1}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(
                    'User ${index + 1}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  subtitle: Text(
                    'Last message preview...',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  onTap: () {
                    
                    Navigator.push(
                      context,
                     MaterialPageRoute(
                      builder: (context) => ChatScreen(
                       userName: 'User ${index + 1}',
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
        bottomNavigationBar: const Navbar(activePage: NavPage.messages),
    );
  }
}
