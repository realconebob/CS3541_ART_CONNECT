import 'dart:ui';

import 'package:flutter/material.dart';
import 'navbar.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Art Connect")),
      body: Center(
        
      ),
      bottomNavigationBar: const Navbar(),
    );
  }
}
