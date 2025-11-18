import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 1. UPDATED CONSTRUCTOR
// We now accept the current data from the profile page.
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
    // 2. INITIALIZE STATE
    // Pre-fill the text fields and selected chips with the user's current data.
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

  // 3. SAVE CHANGES FUNCTION
  // This connects to Firebase and saves the new data.
  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        throw Exception("No user logged in");
      }

      // Get the document reference for the current user
      final docRef = FirebaseFirestore.instance.collection('artists').doc(userId);

      // Update the document in Firestore
      await docRef.update({
        'username': nameController.text,
        'biography': bioController.text,
        'art_categories': _selectedCategories.toList(), // Convert Set back to List
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
        Navigator.pop(context); // Go back to the profile page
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

  // 4. CHIP SELECTION WIDGET
  // This widget builds the selectable chips.
  Widget _buildCategoryChips() {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: _allCategories.map((category) {
        final bool isSelected = _selectedCategories.contains(category);
        return FilterChip(
          label: Text(category),
          selected: isSelected,
          selectedColor: Colors.deepPurple[100],
          checkmarkColor: Colors.deepPurple,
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
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile photo placeholder
              Center(
                child: Stack(
                  children: [
                    const CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey,
                      child: Icon(Icons.person, size: 60, color: Colors.white),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.deepPurple,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            // TODO: Add image picker later
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Image picker not implemented yet.')),
                            );
                          },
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
              
              // 5. ADD THE NEW SECTION TO THE UI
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
                      foregroundColor: Colors.deepPurple,
                      side: const BorderSide(color: Colors.deepPurple),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  
                  // 6. UPDATE THE SAVE BUTTON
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
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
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