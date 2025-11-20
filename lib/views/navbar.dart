import 'package:art_connect/views/home_page.dart';
import 'package:art_connect/views/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:art_connect/views/add_artwork_page.dart';
import 'package:art_connect/views/event_page.dart';
import 'package:art_connect/views/messages_page.dart';



enum NavPage { home, add, messages, profile }

class Navbar extends StatelessWidget {
  final NavPage activePage;

  const Navbar({super.key, required this.activePage});

  @override
  Widget build(BuildContext context) {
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
          IconButton(
            icon: Icon(
              Icons.home,
              color: activePage == NavPage.home ? Colors.white : Colors.white70,
            ),
            onPressed: () {
              if (activePage != NavPage.home) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const Homepage()),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              showSearch(context: context, delegate: CustomSearchDelegate());
            },
          ),
          IconButton(
            icon: Icon(Icons.add_circle, color: activePage == NavPage.add ? Colors.white : Colors.white70),
            onPressed: () {
              // popup modal-
              showModalBottomSheet(
                context: context,
                builder: (BuildContext context) {
                  return Container(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Text(
                          'Create New Post',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ListTile( //accept crit1 : post new art
                          leading: const Icon(Icons.palette),
                          title: const Text('Post New Artwork'),
                          onTap: () {
                            Navigator.pop(context); //close modal
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AddArtworkPage()),
                            );
                          },
                        ),
                        // acceptance crit2: select 'event'
                        ListTile(
                          leading: const Icon(Icons.event),
                          title: const Text('Create New Event'),
                          onTap: () {
                            Navigator.pop(context); // close modal
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AddEventPage()),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              );

            },
          ),
          IconButton(
            icon: const Icon(Icons.message_rounded, color: Colors.white),
              onPressed: () {
              if (activePage != NavPage.messages) {
               Navigator.pushReplacement(
             context,
             MaterialPageRoute(builder: (context) => const MessagesPage()),
           );
          }
          },
          ),
          IconButton(
            icon: Icon(
              Icons.account_circle,
              color: activePage == NavPage.profile
                  ? Colors.white
                  : Colors.white70,
            ),
            onPressed: () {
              if (activePage != NavPage.profile) {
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

class CustomSearchDelegate extends SearchDelegate {
  List<String> searchHistory = [];

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () {
          query = '';
        },
        icon: Icon(Icons.clear),
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () {
        close(context, null);
      },
      icon: Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    List<String> matchQuery = [];
    for (var history in searchHistory) {
      if (history.toLowerCase().contains(query.toLowerCase())) {
        matchQuery.add(history);
      }
    }
    return ListView.builder(
      itemCount: matchQuery.length,
      itemBuilder: (context, index) {
        var result = matchQuery[index];
        return ListTile(title: Text(result));
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    List<String> matchQuery = [];

    for (var history in searchHistory) {
      if (history.toLowerCase().contains(query.toLowerCase())) {
        matchQuery.add(history);
      }
    }
    return ListView.builder(
      itemCount: matchQuery.length,
      itemBuilder: (context, index) {
        var result = matchQuery[index];
        return ListTile(title: Text(result));
      },
    );
  }
}
