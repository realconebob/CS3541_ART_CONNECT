import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import Provider
import 'package:art_connect/theme_provider.dart'; // Import your new class

import 'package:art_connect/views/edit_profile_page.dart';
import 'package:art_connect/views/add_artwork_page.dart';
import 'package:art_connect/views/profile_page.dart';
import 'package:art_connect/views/search_page.dart';
import 'package:art_connect/firebase_options.dart';
import 'package:art_connect/views/auth_gate.dart';
import 'package:art_connect/views/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Wrap the app in the Provider
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Use Consumer to listen to theme changes
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Art Connect',
          
          // Define Light Theme
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.white,
          ),
          
          // Define Dark Theme
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
            // scaffoldBackgroundColor will automatically be dark grey/black
          ),
          
          // This switches between them!
          themeMode: themeProvider.themeMode, 
          
          initialRoute: '/',
          routes: {
            '/': (context) => const AuthGate(
                  clientId:
                      '602449853599-n9amioseg9jchv40atd1acnt2il54pt7.apps.googleusercontent.com',
                ),
          },
        );
      },
    );
  }
}