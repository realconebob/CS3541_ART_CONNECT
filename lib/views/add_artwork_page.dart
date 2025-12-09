import 'dart:convert';
import 'dart:io';
import 'package:art_connect/models/security.dart';
import 'package:image_picker/image_picker.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:art_connect/presenters/add_art_presenter.dart';
import 'package:flutter/material.dart';
import 'package:art_connect/views/navbar.dart';

/*//gemini 2.5 pro was used to format this layout and suggest widgets to use
class AddArtworkPage extends StatefulWidget {
  const AddArtworkPage({super.key});

  @override
  State<AddArtworkPage> createState() => _AddArtworkPageState();
}

class _AddArtworkPageState extends State<AddArtworkPage> {
  final AddArtPresenter _addArtPresenter = AddArtPresenter();
  //these will be used later when we have to store the image data
  String imageId = '';
  File? _imageFile;
  String imageTitle = '';
  String imageDescription = '';
  List<String> imageTags = [];


  */
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class AddArtworkPage extends StatefulWidget {
  const AddArtworkPage({super.key});

  @override
  State<AddArtworkPage> createState() => _AddArtworkPageState();
}

class _AddArtworkPageState extends State<AddArtworkPage> {
  //final _formKey = GlobalKey<FormState>();
  String imageId = '';
  File? _imageFile;
  String imageTitle = '';
  List<String> imageTags = [];
  final AddArtPresenter _addArtPresenter = AddArtPresenter();
  
  
    
  // 1. Add Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  
  // 2. Add loading state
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
  Future<void> postArtwork() async {
    /*if (!_formKey.currentState!.validate()) {
      return; // Don't post if form is invalid
    }*/
    if (_imageFile == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please select an image')),
    );
    return;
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

    var bytes = await _imageFile?.readAsBytes();
      final String imageAsbase64 = base64Encode(bytes as List<int>);
      // 2. Create a new document in the 'posts' collection
      final postRef = FirebaseFirestore.instance.collection('images').doc();

      // 3. Create the data map
      final Map<String, dynamic> imageData = {
        'data': imageAsbase64,
        'id': postRef.id,
        'owners': [userId],
        'title': _titleController.text,
        'description': _descriptionController.text,
        'tags': _tagsController.text.split(','),
      };

      // 4. Set the data in Firestore
      await postRef.set(imageData);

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
        title: const Text('Add New Artwork'),
        actions: [
          // This button triggers the post
          TextButton(
            onPressed: () async {
              try {
                await _addArtPresenter.postArtwork(
                  _imageFile!, 
                  _titleController.text,       
                  _descriptionController.text, 
                  _tagsController.text         
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Artwork uploaded successfully!')),
                  );
                  Navigator.pop(context);
                }
              } catch (e) {
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Upload failed: $e')),
                  );
                }
              } finally {
                
                if (mounted) {
                  setState(() {
                    _isLoading = false;
                  });
                }
              }
            },
            child: const Text(
              'POST',
              
              style: TextStyle(
                inherit: true,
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
                    final File? pickedImage = await _addArtPresenter
                        .pickImageFromGallery();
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
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  
                ),

                const SizedBox(height: 16),

                // --- Tags Field ---
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 5,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  
                  controller: _tagsController,
                  decoration: const InputDecoration(
                    labelText: 'Tags (comma separated)',
                    hintText: 'e.g., painting, digital, watercolor',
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
