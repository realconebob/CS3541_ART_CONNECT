import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:art_connect/theme_provider.dart';
import 'package:art_connect/firebase_options.dart';
import 'package:art_connect/views/auth_gate.dart';
import 'package:art_connect/views/home_page.dart';
import 'package:art_connect/views/add_artwork_page.dart';
import 'package:art_connect/views/profile_page.dart';
import 'package:art_connect/views/search_page.dart';
import 'package:art_connect/views/edit_profile_page.dart';
import 'package:art_connect/views/settings_page.dart';
import 'package:art_connect/views/event_page.dart';
import 'package:art_connect/views/messages_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Wrap the app in the Provider so it can listen to theme changes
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
    // Use Consumer to listen to the ThemeProvider
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        
        // Define the Green Color from the other branch
        const primaryGreen = Color.fromARGB(255, 11, 70, 16);

        return MaterialApp(
          title: 'Art Connect',
          
          // --- 1. Define Light Theme ---
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(seedColor: primaryGreen),
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.white,
            appBarTheme: const AppBarTheme(
              backgroundColor: primaryGreen,
              foregroundColor: Colors.white,
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: primaryGreen,
              selectedItemColor: Colors.white,
              unselectedItemColor: Colors.white70,
            ),
          ),
          
          // --- 2. Define Dark Theme ---
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryGreen,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
            // Scaffold background automatically becomes dark grey/black in dark mode
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey[900],
              foregroundColor: Colors.white,
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: Colors.grey[900],
              selectedItemColor: primaryGreen,
              unselectedItemColor: Colors.grey,
            ),
          ),
          
          // --- 3. Connect the Switch ---
          // This tells the app which theme to use based on the provider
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