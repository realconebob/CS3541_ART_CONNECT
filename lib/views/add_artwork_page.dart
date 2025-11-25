import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:art_connect/presenters/add_art_presenter.dart';
import 'package:flutter/material.dart';

class AddArtworkPage extends StatefulWidget {
  const AddArtworkPage({super.key});

  @override
  State<AddArtworkPage> createState() => _AddArtworkPageState();
}

class _AddArtworkPageState extends State<AddArtworkPage> {
  final AddArtPresenter _addArtPresenter = AddArtPresenter();
  String imageId = '';
  File? _imageFile;
  String imageTitle = '';
  String imageDescription = '';
  List<String> imageTags = [];
  bool _isLoading = false; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Artwork'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(color: Colors.blue),
            )
          else
            TextButton(
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;
                
                if (user != null) {
                  if (_imageFile == null) {
                     ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select an image first.')),
                    );
                    return;
                  }

                  setState(() => _isLoading = true); 

                  try {
                    // --- FIX: Await the upload and Catch Errors ---
                    await _addArtPresenter.uploadPost(
                      imageTitle,
                      imageDescription,
                      imageId,
                      imageTags,
                      _imageFile,
                      user.uid, 
                    );

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Artwork uploaded successfully!')),
                      );
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    // --- THIS WILL SHOW YOU THE REAL ERROR ---
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Upload Failed: $e'),
                          duration: const Duration(seconds: 5),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } finally {
                    if (mounted) {
                      setState(() => _isLoading = false);
                    }
                  }

                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('You must be signed in to post.'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                }
              },
              child: const Text(
                'POST',
                style: TextStyle(
                  color: Colors.blue,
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
                  onTap: () async {
                    final File? pickedImage = await _addArtPresenter.pickImageFromGallery();
                    if (pickedImage != null) {
                      setState(() {
                        _imageFile = pickedImage;
                      });
                    }
                  },
                  child: Container(
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      border: Border.all(color: Colors.grey[400]!),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: _imageFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: Image.file(_imageFile!, fit: BoxFit.cover),
                          )
                        : const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('Tap to select an image'),
                              ],
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                  onChanged: (value) => setState(() => imageTitle = value),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  onChanged: (value) => setState(() => imageDescription = value),
                  decoration: const InputDecoration(labelText: 'Description (Optional)', border: OutlineInputBorder()),
                  maxLines: 5,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  onChanged: (value) {
                    setState(() {
                      imageTags = value.split(',').map((tag) => tag.trim()).where((tag) => tag.isNotEmpty).toList();
                    });
                  },
                  decoration: const InputDecoration(labelText: 'Tags (comma separated)', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}