import 'package:flutter/material.dart';
import 'navBar.dart';
import '/data/mock_data.dart';

/// The dedicated screen for searching artists and art pieces.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List<Map<String, String>> _filteredResults = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredResults = mockAllSearchResults; 
    _searchController.addListener(_performSearch);
  }

  @override
  void dispose() {
    _searchController.removeListener(_performSearch);
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredResults = mockAllSearchResults.where((item) {
        return item['title']!.toLowerCase().contains(query) ||
               item['subtitle']!.toLowerCase().contains(query) ||
               item['type']!.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Art/Artist name or description.'),
      ),
      body: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Art/Artist name or description.', // Matches wireframe
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30.0),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade200,
              contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
            ),
          ),
        ),

        Expanded(
          child: _filteredResults.isEmpty && _searchController.text.isNotEmpty
              ? const Center(child: Text('No results found for your query.'))
              : ListView.builder(
                  itemCount: _filteredResults.length,
                  itemBuilder: (context, index) {
                    final item = _filteredResults[index];
                    return ListTile(
                      leading: Icon(
                        item['type'] == 'Artist' ? Icons.person_outline : Icons.palette_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(item['title']!),
                      subtitle: Text(item['subtitle']!),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // Action to navigate to the specific artist or art piece profile
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Tapped on: ${item['title']}'))
                        );
                      },
                    );
                  },
                ),
        ),
        
      ],
    ),
    bottomNavigationBar: const Navbar(activePage: NavPage.profile),
    );
    
  }
}
