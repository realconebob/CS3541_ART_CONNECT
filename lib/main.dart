import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'auth_gate.dart';
import 'views/add_artwork_page.dart';

//
// Need the main, which will run the app, providing the main stateless widget
//
Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized;

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

/// MyApp - the main stateless widget. It sets up the
///views used in this simple application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application and launches the
  // main view --> MyHomePge
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Art Connect',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/add',
      routes: {
        '/': (context) => const AuthGate(clientId:  'YOUR_GOOGLE_CLIENT_ID'), // Replace with your actual client ID
        '/add': (context) => const AddArtworkPage(),
        
      },
    );
  }
}
