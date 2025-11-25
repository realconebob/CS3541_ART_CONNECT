import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:art_connect/theme_provider.dart';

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
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        
        // --- LIGHT THEME ---
        final lightTheme = ThemeData(
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          
          // AppBar Theme
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white, // Text/Icon color
          ),
          
          // Bottom Nav Bar Theme
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Colors.white,
            selectedItemColor: Colors.deepPurple,
            unselectedItemColor: Colors.grey,
          ),
        );

        // --- DARK THEME ---
        final darkTheme = ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          // Scaffold background automatically becomes dark grey
          
          // AppBar Theme
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.grey[900],
            foregroundColor: Colors.white,
          ),
          
          // Bottom Nav Bar Theme
          bottomNavigationBarTheme: BottomNavigationBarThemeData(
            backgroundColor: Colors.grey[900],
            selectedItemColor: Colors.deepPurpleAccent,
            unselectedItemColor: Colors.grey,
          ),
        );

        // --- HIGH CONTRAST THEME ---
        final highContrastTheme = ThemeData(
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.highContrastDark(
            primary: Colors.yellowAccent,
            secondary: Colors.white,
            surface: Colors.black,
            onSurface: Colors.white,
          ),
          scaffoldBackgroundColor: Colors.black,
          useMaterial3: true,
          
          // AppBar Theme
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.black,
            foregroundColor: Colors.yellowAccent,
          ),
          
          // Bottom Nav Bar Theme
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Colors.black,
            selectedItemColor: Colors.yellowAccent,
            unselectedItemColor: Colors.white,
          ),
          
          iconTheme: const IconThemeData(color: Colors.yellowAccent),
          textTheme: const TextTheme(
            bodyMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            titleMedium: TextStyle(color: Colors.yellowAccent, fontWeight: FontWeight.bold),
          ),
        );

        // Logic to select theme
        ThemeData activeTheme;
        if (themeProvider.isHighContrast) {
          activeTheme = highContrastTheme;
        } else if (themeProvider.isDarkMode) {
          activeTheme = darkTheme;
        } else {
          activeTheme = lightTheme;
        }

        return MaterialApp(
          title: 'Art Connect',
          theme: activeTheme, 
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