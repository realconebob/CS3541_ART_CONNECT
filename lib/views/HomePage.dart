import 'package:flutter/material.dart';
import 'NavBar.dart';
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
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            
          ],
        ),
      ),
      bottomNavigationBar: const Navbar(),
    );
  }
}

