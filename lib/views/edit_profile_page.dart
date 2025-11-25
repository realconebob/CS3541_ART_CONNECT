import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:art_connect/models/image_object.dart';
import 'package:art_connect/presenters/add_art_presenter.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/models/artist.dart'; 
import 'package:art_connect/models/security.dart'; 
import 'package:art_connect/shared.dart'; 

class EditProfilePage extends StatefulWidget {
  final String currentName;
  final String currentBio;
  final List<String> currentCategories;

  const EditProfilePage({
    super.key,
    required this.currentName,
    required this.currentBio,
    required this.currentCategories,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  bool _isLoading = false;
  File? _imageFile; // To store the picked image
  final AddArtPresenter _addArtPresenter = AddArtPresenter(); // Instance of your presenter

  // A full list of categories your app supports.
  final List<String> _allCategories = [
    'Painting', 'Sculpture', 'Digital Art', 'Photography',
    'Illustration', 'Street Art', 'Ceramics', 'Textile Art'
  ];
  
  // A Set to hold the user's selected categories efficiently.
  Set<String> _selectedCategories = {};

  @override
  void initState() {
    super.initState();
    // Initialize state with current data
    nameController.text = widget.currentName;
    bioController.text = widget.currentBio;
    _selectedCategories = Set<String>.from(widget.currentCategories);
  }

  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    super.dispose();
  }

  // Function to pick image using the presenter
  Future<void> _pickImage() async {
    try {
      final File? pickedImage = await _addArtPresenter.pickImageFromGallery();
      if (pickedImage != null) {
        setState(() {
          _imageFile = pickedImage;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  // Save Changes Function
  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        throw Exception("No user logged in");
      }

      // 1. Upload Image if one is selected
      String? pfpId;
      if (_imageFile != null) {
        // Create a simple ID for the PFP
        String newImageId = "pfp_$userId";

        // Create the ImageObject
        final newPfp = ImageObject(
          title: "Profile Picture",
          desc: "Profile picture for user $userId",
          id: newImageId,
          tags: ["profile_picture"],
          file: _imageFile!,
        );

        // Get the DBI instance
        final DBI dbi = FlutterFireDBI.getInstance;
        
        IArtist? currentArtist;
        try {
           currentArtist = await Artist.artistFromDB(dbi, userId);
        } catch (e) {}

        if (currentArtist != null) {
             await dbi.uploadImages([newPfp], target: currentArtist);
             pfpId = newImageId;
        } else {
             //this replicates what `uploadImages` does
             final DocumentReference doc = FirebaseFirestore.instance
                .collection('images') // Using the string from FFDBICollections
                .doc(newPfp.getImageId);
             await doc.set(await newPfp.formatForUpload(), SetOptions(merge: true));
             pfpId = newImageId;
        }
      }


      // update user profile data
      final docRef = FirebaseFirestore.instance.collection('artists').doc(userId);

      Map<String, dynamic> updateData = {
        'username': nameController.text,
        'biography': bioController.text,
        'art_categories': _selectedCategories.toList(),
      };
      
      if (pfpId != null) {
        updateData['pfp_id'] = pfpId;
      }

      // update doc in firestore
      await docRef.set(updateData, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
        Navigator.pop(context); //back to profile page
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Chip Selection Widget
  Widget _buildCategoryChips() {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: _allCategories.map((category) {
        final bool isSelected = _selectedCategories.contains(category);
        return FilterChip(
          label: Text(category),
          selected: isSelected,
          //selectedColor: const Color.fromARGB(255, 89, 0, 254),
          //checkmarkColor: const Color.fromARGB(255, 234, 8, 8),
          onSelected: (bool selected) {
            setState(() {
              if (selected) {
                _selectedCategories.add(category);
              } else {
                _selectedCategories.remove(category);
              }
            });
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,//Colors.deepPurple,
        //foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile photo selection
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      //backgroundColor: Colors.grey,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : null, // Display picked image
                      child: _imageFile == null
                          ? const Icon(Icons.person, size: 60, )//color: Colors.white)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.blueAccent,//Color.fromARGB(255, 0, 255, 8),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                          ),
                          onPressed: _pickImage, // Call _pickImage when pressed
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              const Text(
                'Name',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: 'Enter your name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Bio',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: bioController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Write a short bio',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Art Interests Section
              const Text(
                'Your Art Interests',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _buildCategoryChips(),
              ),
              
              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: _isLoading ? null : () { // Disable if loading
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      //foregroundColor: const Color.fromARGB(255, 93, 0, 255),
                      //side: const BorderSide(color: Color.fromARGB(255, 255, 0, 174)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  
                  // Save Button
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveChanges, // Disable if loading
                    icon: _isLoading 
                        ? Container( // Show loading spinner
                            width: 24,
                            height: 24,
                            padding: const EdgeInsets.all(2.0),
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: const Text('Save Changes'),
                    style: ElevatedButton.styleFrom(
                      //backgroundColor: Colors.blue,
                      //foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}