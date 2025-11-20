import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:json_theme/json_theme.dart';
import 'package:flutter/services.dart'; // For rootBundle
import 'dart:convert'; // For jsonDecode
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
  final themeStr = await rootBundle.loadString('assets/appainter_theme.json');
  final themeJson = jsonDecode(themeStr);

  final theme = ThemeDecoder.decodeThemeData(themeJson)!;  
  

  runApp(MyApp(theme: theme));
}

class MyApp extends StatelessWidget {
  final ThemeData theme;
  const MyApp({super.key, required this.theme});
  
  
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Art Connect',
      theme: theme,
      darkTheme: theme.copyWith(brightness: Brightness.dark, 
      scaffoldBackgroundColor: const Color.fromARGB(70, 106, 106, 106),
      textTheme: Typography.whiteCupertino,
      
      appBarTheme: theme.appBarTheme.backgroundColor,
      
      ),

      themeMode: ThemeMode.system,
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthGate(
          clientId:
              '602449853599-n9amioseg9jchv40atd1acnt2il54pt7.apps.googleusercontent.com',
        ),
      },
    );
  }
}
