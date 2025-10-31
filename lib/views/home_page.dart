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
         color: Colors.blueAccent[100],
         child: SizedBox(
          width: 550,
          height: 350,

         ),
        ),
      ),
      bottomNavigationBar: const Navbar(activePage: NavPage.home),
    );
  }
}

