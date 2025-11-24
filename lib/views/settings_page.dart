import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isDarkMode = false;
  // --- NEW STATE VARIABLES FOR EVENT PREFERENCES ---
  String _selectedLocation = "Not Set"; // 1. Given: User is on settings page
  double _proximity = 25.0; // Default proximity

  // Function to show a confirmation dialog for logout
  Future<void> _showLogoutConfirmation() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User must tap a button
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to log out?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Dismiss the dialog
              },
            ),
            TextButton(
              child: const Text('Logout'),
              onPressed: () async {
                // 1. Dismiss the dialog
                Navigator.of(dialogContext).pop(); 
                
                // 2. Sign out
                await FirebaseAuth.instance.signOut();
                
                // 3. Force navigate to the root ('/') and remove all other pages.
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/', 
                    (Route<dynamic> route) => false
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      
      
      appBar: AppBar(
        leading: BackButton(),
        title: const Text("Settings"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary
      ),
      body: ListView(
      
        children: [
          
          SwitchListTile(
            title: const Text('Dark Mode'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: _isDarkMode,
            onChanged: (bool value) {
              setState(() {
                _isDarkMode = value;
              });
              // show message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Dark mode not implemented yet.')),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Manage Notifications'),
            titleTextStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            
            onTap: () {
              // TODO: Navigate to a new notification settings page
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notification settings not implemented yet.')),
              );
            },
          ),
          
          //event preferences UI
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              'Event Preferences',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                //color: Color.fromARGB(255, 30, 91, 30),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Preferred Event Location'),
            subtitle: Text(_selectedLocation),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              //user sets or updates their preferred location using google maps
              // This is the placeholder for that action.
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Google Maps location picker not implemented yet.')),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Event Proximity (${_proximity.toInt()} miles)',
                  style: const TextStyle(fontSize: 16),
                ),
                Slider(
                  value: _proximity,
                  min: 5,  // min 5 miles
                  max: 100, // max 100 miles
                  divisions: 19, // inc/dec of 5 miles
                  label: '${_proximity.toInt()} miles',
                  onChanged: (double value) {
                    setState(() {
                      _proximity = value;
                    });
                  },
                  onChangeEnd: (double value) {
                    // user home feed will include events now
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Proximity set to ${value.toInt()} miles.')),
                    );
                  },
                ),
              ],
            ),
          ),
    

          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () async {
              await _showLogoutConfirmation();
            },
          ),
        ],
      ),
    );
  }
}