import 'package:art_connect/views/home_page.dart';
import 'package:art_connect/views/add_artwork_page.dart';
import 'package:art_connect/views/edit_profile_page.dart';
import 'package:art_connect/views/profile_page.dart';
import 'package:art_connect/views/search_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'views/auth_gate.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';

//
// Need the main, which will run the app, providing the main stateless widget
//
Future<void> main() async{
  
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Art Connect',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthGate(clientId:  'YOUR_GOOGLE_CLIENT_ID'), // Replace with your actual client ID
        '/home': (context) => const Homepage(),
        '/search':(context) => const SearchPage(),
        '/add': (context) => const AddArtworkPage(),
        '/profile': (context) => const ProfilePage(),
        '/edit-profile': (context) => const EditProfilePage(), 
      },
    );
  }
}