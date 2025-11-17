import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:art_connect/views/edit_profile_page.dart';
import 'package:art_connect/views/add_artwork_page.dart';
import 'package:art_connect/views/profile_page.dart';
import 'package:art_connect/views/search_page.dart';
import 'package:art_connect/firebase_options.dart';
import 'package:art_connect/views/auth_gate.dart';
import 'package:art_connect/views/home_page.dart';

//
// Need the main, which will run the app, providing the main stateless widget
//
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  final ThemeMode _themeMode = ThemeMode.system;
  
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Art Connect',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      darkTheme: ThemeData.dark(
        useMaterial3: true,
      ),

      themeMode: ThemeMode.system,
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthGate(
          clientId:
              '602449853599-n9amioseg9jchv40atd1acnt2il54pt7.apps.googleusercontent.com',
        ), // Replace with your actual client ID
        '/home': (context) => const Homepage(),
        '/search': (context) => const SearchPage(),
        '/add': (context) => const AddArtworkPage(),
        '/profile': (context) => const ProfilePage(),
        '/edit-profile': (context) => const EditProfilePage(),
      },
    );
  }
}
