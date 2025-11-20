import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  final String userName;

  const ChatScreen({super.key, required this.userName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

// Temporary mock message data for demo purposes.
// Later, messages will be fetched dynamically from the database.


  final List<Map<String, dynamic>> messages = [
    {'text': 'message 1', 'isMe': false},
    {'text': 'message 2', 'isMe': true},
    {'text': 'message 3', 'isMe': false},
  ];


    // TODO: Replace this local message logic with Firebase integration once the backend is ready.
// The final version will send the message to Firestore like this:
/*
FirebaseFirestore.instance.collection('messages').add({
  'senderId': currentUserId,
  'receiverId': widget.userId,
  'text': _controller.text,
  'timestamp': FieldValue.serverTimestamp(),
}); 
*/
//vvvvvvv 
  void sendMessage() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      messages.add({'text': _controller.text, 'isMe': true});
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(

        

        backgroundColor: Colors.deepPurple,
        title: Text(widget.userName),

        leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          Navigator.pop(context); // Go back to the MessagesPage
        },
       ),
      ),
      
      body: Column(
        children: [
          Expanded(

            // TODO: Replace the static `messages` list with a Firestore stream once backend is connected.
            // This ListView will later use a StreamBuilder to listen for live message updates from Firebase.
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                return Align(
                  alignment:
                      msg['isMe'] ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: msg['isMe']
                          ? Colors.deepPurple.shade100
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(msg['text']),
                  ),
                );
              },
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