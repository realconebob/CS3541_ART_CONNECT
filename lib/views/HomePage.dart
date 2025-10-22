import 'package:flutter/material.dart';
import 'package:art_connect/views/navBar.dart';

class Homepage extends StatefulWidget{
  const Homepage ({super.key});

  @override
  State<Homepage > createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: navBar(context: context),
          ),
        ],
      ),
    );
  }
}

