import 'dart:io';
import 'package:flutter/material.dart';
import 'package:art_connect/views/navbar.dart';

//gemini 2.5 pro was used to format this layout and suggest widgets to use
class AddArtworkPage extends StatefulWidget {
  const AddArtworkPage({super.key});

  @override
  State<AddArtworkPage> createState() => _AddArtworkPageState();
}

class _AddArtworkPageState extends State<AddArtworkPage> {
  //these will be used later when we have to store the image data
  String imageId = '';
  File? _imageFile;
  String imageTitle = '';
  String imageDescription = '';
  List<String> imageTags = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Artwork'),
        actions: [
          // This button triggers the post
          TextButton(
            // TODO: update this to send the data to presenter when presenter is made
            onPressed: null,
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
                  //this triggers the image selection
                  onTap: null, //update this as well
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
                            child: Image.file(
                              _imageFile!,
                              fit: BoxFit.cover,
                            ),
                          )
                        //we show this filler if _imageFile is null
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

                // --- Title Field ---
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // --- Description Field ---
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 5,
                ),
                const SizedBox(height: 16),

                // --- Tags Field ---
                TextFormField(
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