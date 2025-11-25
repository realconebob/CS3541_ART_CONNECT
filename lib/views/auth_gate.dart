import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart';
import 'package:art_connect/views/home_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.clientId});

  final Homepage _homePage = const Homepage();
  final String clientId;
  

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SignInScreen(
            providers: [
              EmailAuthProvider(),
              GoogleProvider(clientId: clientId),
            ],
            headerBuilder: (context, constraints, shrinkOffset) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: AspectRatio(
                  aspectRatio: 1,
                  // --- FIX: Use the correct asset path ---
                  child: Image.asset('assets/images/placeholder.png'), 
                ),
              );
            },
            subtitleBuilder: (context, action) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  action == AuthAction.signIn
                      ? 'Welcome to FlutterFire UI! Please sign in to continue.'
                      : 'Welcome to FlutterFire UI! Please create an account to continue.',
                ),
              );
            },
            footerBuilder: (context, action) {
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'By signing in, you agree to our terms and conditions.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    // Continue as guest / anonymous sign-in
                    TextButton(
                      onPressed: () async {
                        try {
                          await FirebaseAuth.instance.signInAnonymously();
                        } on FirebaseAuthException catch (e) {
                          // Show a simple snackbar on error
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Guest sign-in failed: ${e.message}',
                              ),
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Guest sign-in failed'),
                            ),
                          );
                        }
                      },
                      child: const Text('Continue as guest'),
                    ),
                  ],
                ),
              );
            },
          );
        }
        
        // Create artist document if missing (Simple implementation)
        final user = snapshot.data!;
        final artistsRef = FirebaseFirestore.instance.collection('artists').doc(user.uid);

        artistsRef.get().then((doc) {
            if (!doc.exists) {
              artistsRef.set({
              'artistId': user.uid,
              'username': user.email != null
              ? user.email!.split('@')[0] 
              : 'Unknown User',
             'biography': '',
             });
            }
        });

        return _homePage;
      },
    );
  }
}