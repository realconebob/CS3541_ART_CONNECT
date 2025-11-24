import 'dart:convert';
import 'dart:io';

import 'package:art_connect/views/navbar.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class AddArtworkPage extends StatefulWidget {
  const AddArtworkPage({super.key});

  @override
  State<AddArtworkPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddArtworkPage> {
 
  //String _eventType = 'Showcase';  Default value
final ImagePicker _picker = ImagePicker();
  // 1. Add Controllers
  final _titleController = TextEditingController();
   
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  
  // 2. Add loading state
  File? _imageFile;
  bool _isLoading = false;

  // 3. Clean up controllers
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  // 4. Implement the Post function
  Future<void> _postArtwork() async {
   

    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Get the current user ID
      final user = FirebaseAuth.instance.currentUser;
      print(user);
      if (user == null) {
        throw Exception("No user logged in");
      }
      final String userId = user.uid;
      print(userId);
      final bytes = await _imageFile!.readAsBytes();
      print(bytes);
      final String base64Image = base64Encode(bytes);
      print(base64Image);
      if (base64Image.length > 1000000) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image is too large for database storage')),
        );
      }
      // 2. Create a new document in the 'posts' collection
      final postRef = FirebaseFirestore.instance.collection('images').doc();
      
      // 3. Create the data map
      final Map<String, dynamic> imageData = {
        'id': postRef.id,
        'owners': [userId],
        'data': base64Image,
        'title': _titleController.text,
        'tags': _tagsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty)
          .toList(),
        'description': _descriptionController.text,
        
      };

      // 4. Set the data in Firestore
      await postRef.set(imageData, SetOptions(merge: true));

      // 5. Show success and pop page
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('image posted successfully!')),
        );
        Navigator.pop(context);
      }

    } catch (e) {
      // 6. Handle errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post image: $e')),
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
   Future<File?> pickImageFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 25);

    if (image != null) {
      final fileToReturn = File(image.path);
      return fileToReturn;
    } else {
      return null;
    }
  }


    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Add New Artwork'),
        titleTextStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.onSurface),
        actions: [
          // This button triggers the post
          TextButton(
            
            onPressed: () {
              _postArtwork();
            },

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  //this triggers the image selection
                  //update this to callbacks instead of direct function call
                  onTap: () async {
                    final File? pickedImage = await pickImageFromGallery();
                    if (pickedImage != null) {
                      setState(() {
                        _imageFile = pickedImage;
                      });
                    }
                  },
                  child: Container(
                    height: 250,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      border: Border.all(color: Theme.of(context).colorScheme.outline),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: _imageFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: Image.file(_imageFile!, fit: BoxFit.cover),
                          )
                        //we show this filler if _imageFile is null
                        : const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 8),
                                Text('Tap to select an image'),
                                
                              ],
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),

                // --- Title Field ---
                TextFormField(
                  controller: _titleController, // Used controller
                  style: TextStyle(color: Theme.of(context).colorScheme.onInverseSurface),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    labelStyle: TextStyle(inherit: true),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // --- Description Field ---
                TextFormField(
                  controller: _descriptionController,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    labelStyle: TextStyle(inherit: true),
                    
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 5,
                ),
                const SizedBox(height: 16),

                // --- Tags Field ---
                TextFormField(
                  controller: _tagsController,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  decoration: const InputDecoration(
                    labelText: 'Tags (comma separated)',
                    labelStyle: TextStyle(inherit: true),
                    hintText: 'e.g., painting, digital, watercolor',
                    hintStyle: TextStyle(inherit: true),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const Navbar(activePage: NavPage.add),
    );
  }
}
