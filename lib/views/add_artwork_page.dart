import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

//gemini 2.5 pro was used to format this layout
class AddArtworkPage extends StatefulWidget {
  const AddArtworkPage({super.key});

  @override
  State<AddArtworkPage> createState() => _AddArtworkPageState();
}

class _AddArtworkPageState extends State<AddArtworkPage> {
 
  // This will hold the image file after the user picks one
  File? _imageFile;
  
  // Controllers to get text from TextFormFields
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  
  // A key to manage the Form state, e.g., for validation
  final _formKey = GlobalKey<FormState>();

  //use image picker package to let the user select a picture from files
  Future<void> _pickImage() async {
    
    
    final ImagePicker picker = ImagePicker();
    
    // XFile is a file abstraction to cross OS
    //we can add imagesource.camera as well to let them take pictures directly
    
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    // 2. If the user picks a file, update the state
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  //we submit the file to firebase here (WE NEED TO VALIDATE IT IS AN IMAGE FILE)
  Future<void> _submitArtwork() async {
    
    //TODO: add file validation

    if (_imageFile == null) {

      // Show an error if no image is selected
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image to upload.')),
      );
      return;
    }

    
    // (You'll want a more robust loading state management)
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploading Artwork')),
      );
    
    // Get all the data
    final String title = _titleController.text;
    final String description = _descriptionController.text;
    final String tags = _tagsController.text;
    final File image = _imageFile!;

    //TODO: upload the image/data to firestore
    
    
    
    
    
    // TODO: add outcomes for success and failure

    /*ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Artwork Uploaded!')),
    );
    Navigator.of(context).pop();
    */
  }

  @override
  void dispose() {
    // Always dispose of controllers
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Artwork'),
        actions: [
          // This button triggers the submission
          TextButton(
            onPressed: _submitArtwork,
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
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                
                GestureDetector(
                  onTap: _pickImage,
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
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  // TODO: add validation
                ),
                const SizedBox(height: 16),

                // --- Description Field ---
                TextFormField(
                  controller: _descriptionController,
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
                  controller: _tagsController,
                  decoration: const InputDecoration(
                    labelText: 'Tags (Optional)',
                    hintText: 'e.g., painting, digital, watercolor',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}