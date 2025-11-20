import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddEventPage extends StatefulWidget {
  const AddEventPage({super.key});

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  final _formKey = GlobalKey<FormState>();
  String _eventType = 'Showcase'; // Default value

  // 1. Add Controllers
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  // 2. Add loading state
  bool _isLoading = false;

  // 3. Clean up controllers
  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // 4. Implement the Post function
  Future<void> _postEvent() async {
    if (!_formKey.currentState!.validate()) {
      return; // Don't post if form is invalid
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Get the current user ID
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("No user logged in");
      }
      final String userId = user.uid;

      // 2. Create a new document in the 'posts' collection
      final postRef = FirebaseFirestore.instance.collection('posts').doc();

      // 3. Create the data map
      final Map<String, dynamic> eventData = {
        'postId': postRef.id,
        'ownerId': userId,
        'postType': 'Event', // To distinguish from artwork
        'title': _titleController.text,
        'eventType': _eventType,
        'location': _locationController.text,
        'description': _descriptionController.text,
        'createdAt': FieldValue.serverTimestamp(),
        'rsvps': [], // Ready for your next user story!
        'likes': 0,
      };

      // 4. Set the data in Firestore
      await postRef.set(eventData);

      // 5. Show success and pop page
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event posted successfully!')),
        );
        Navigator.pop(context);
      }

    } catch (e) {
      // 6. Handle errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post event: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Create New Event'),
        actions: [
          // 5. Connect the TextButton to the new logic
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(color: Colors.white),
            )
          else
            TextButton(
              onPressed: _postEvent, // <-- Call the new function
              child: const Text(
                'POST',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 6. Connect Controllers to TextFormFields
                TextFormField(
                  controller: _titleController, // <-- Connect controller
                  decoration: const InputDecoration(
                    labelText: 'Event Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _eventType,
                  decoration: const InputDecoration(
                    labelText: 'Event Type',
                    border: OutlineInputBorder(),
                  ),
                  items: <String>['Showcase', 'Workshop']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _eventType = newValue!;
                    });
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _locationController, // <-- Connect controller
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'e.g., "Online" or "123 Main St"',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _descriptionController, // <-- Connect controller
                  decoration: const InputDecoration(
                    labelText: 'Description & Participation',
                    hintText: 'Add details about your event, how to join, etc.',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 5,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}