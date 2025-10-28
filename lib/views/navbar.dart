import 'package:flutter/material.dart';
import '/views/HomePage.dart';
import '/views/search_page.dart';
import '/views/add_artwork_page.dart';
import '/views/profile_page.dart';
// Note: You will need to create a 'dm_page.dart' for the message icon to work

class Navbar extends StatelessWidget {
  /// Add this 'currentPage' field. This will tell the navbar which page it's on.
  /// We will pass "Home", "Search", "Profile", etc. from each page.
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
          // --- HOME ICON ---
          IconButton(
            // Use a ternary operator to change color if active
            icon: Icon(Icons.home, color: isHome ? Colors.white : Colors.white70),
            onPressed: () {
              // Only navigate if NOT already on this page
              if (!isHome) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const Homepage()),
                );
              }
            },
          ),
          
          // --- SEARCH ICON ---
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

          // --- ADD ARTWORK ICON ---
          IconButton(
            icon: Icon(Icons.add_circle, color: isAdd ? Colors.white : Colors.white70),
            onPressed: () {
              // "Add" is a pop-up action, so we use 'push' (not 'pushReplacement')
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddArtworkPage()),
              );
            },
          ),

          // --- MESSAGES ICON ---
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

          // --- PROFILE ICON ---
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

// You can REMOVE the CustomSearchDelegate class from this file.
// It's no longer needed because we are navigating to 'search_page.dart' instead.