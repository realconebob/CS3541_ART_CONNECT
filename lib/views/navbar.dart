import 'package:flutter/material.dart';
import '/views/home_page.dart';
import '/views/search_page.dart';
import '/views/add_artwork_page.dart';
import '/views/profile_page.dart';

class Navbar extends StatelessWidget {
  final String currentPage;
  
  const Navbar({
    super.key,
    required this.currentPage,
  });

  @override
  Widget build(BuildContext context) {
    // These boolean flags will check which page is active
    final bool isHome = currentPage == 'Home';
    final bool isSearch = currentPage == 'Search';
    final bool isAdd = currentPage == 'Add';
    final bool isMessages = currentPage == 'Messages';
    final bool isProfile = currentPage == 'Profile';

    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // - HOME ICON -
          IconButton(
          
            icon: Icon(Icons.home, color: isHome ? Colors.white : Colors.white70),
            onPressed: () {
              // only navigate if NOT already on this page
              if (!isHome) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const Homepage()),
                );
              }
            },
          ),
          
          // - SEARCH ICON -
          IconButton(
            icon: Icon(Icons.search, color: isSearch ? Colors.white : Colors.white70),
            onPressed: () {
              if (!isSearch) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const SearchPage()),
                );
              }
            },
          ),

          // - ADD ARTWORK ICON -
          IconButton(
            icon: Icon(Icons.add_circle, color: isAdd ? Colors.white : Colors.white70),
            onPressed: () {
              
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddArtworkPage()),
              );
            },
          ),

          // - MESSAGES ICON -
          IconButton(
            icon: Icon(Icons.message_rounded, color: isMessages ? Colors.white : Colors.white70),
            onPressed: () {
              // TODO: Create a 'DmPage' and link it here
              // if (!isMessages) {
              //   Navigator.pushReplacement(
              //     context,
              //     MaterialPageRoute(builder: (context) => const DmPage()),
              //   );
              // }
            },
          ),

          // - PROFILE ICON -
          IconButton(
            icon: Icon(Icons.account_circle, color: isProfile ? Colors.white : Colors.white70),
            onPressed: () {
              if (!isProfile) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
