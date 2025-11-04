import 'package:flutter/material.dart';

class AddEventPage extends StatefulWidget {
  const AddEventPage({super.key});

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  final _formKey = GlobalKey<FormState>();
  String _eventType = 'Showcase'; // Default value
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Event'),
        actions: [
          TextButton(
            onPressed: () {
              // TODO: Add logic to save the event to Firebase
              if (_formKey.currentState!.validate()) {
                // Acceptance Criteria 3: Event will be posted (for now, a pop-up)
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Event posted! (Not really)')),
                );
                Navigator.pop(context);
              }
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
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // acceptance crit 2: add details like type
                TextFormField(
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

                // Acceptance Criteria 2: Add details like location
                TextFormField(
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
                
                // Acceptance Criteria 2: Add details like participation
                TextFormField(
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