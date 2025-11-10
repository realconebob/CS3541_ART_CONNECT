import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isDarkMode = false;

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
                
                // 3. --- THIS IS THE FIX ---
                // Force navigate to the root ('/') and remove all other pages.
                // Your AuthGate lives at '/' and will see you are signed out,
                // then show the SignInScreen.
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
      backgroundColor: Colors.white,
      
      appBar: AppBar(
        leading: BackButton(),
        title: const Text("Settings"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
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
              // Show simple feedback
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Dark mode not implemented yet.')),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Manage Notifications'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Navigate to a new notification settings page
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notification settings not implemented yet.')),
              );
            },
          ),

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