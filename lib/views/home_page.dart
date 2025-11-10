import 'package:flutter/material.dart';
import 'package:art_connect/views/navbar.dart';

class Homepage extends StatefulWidget{
  const Homepage ({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Art Connect"),
      ),
      body: Center(
        child: Card(
          elevation: 50,
          shadowColor: Colors.black,
          color: Colors.blueAccent[100], //idk random
          child: Image.asset(
                'assets/images/placeholder.png',  //forfirebase testing
                fit: BoxFit.cover, //image covers box
              ),
        ),
      ),
      bottomNavigationBar: const Navbar(activePage: NavPage.home),
    );
  }
}

