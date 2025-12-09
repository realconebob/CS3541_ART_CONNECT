class ProfileParser {
  // parses username and defaults to new artist
  static String parseUsername(Map<String, dynamic>? data) {
    if (data == null) return 'New Artist';
    return data['username'] as String? ?? 'New Artist';
  }

  // parses bio and defaults to a prompt
  static String parseBio(Map<String, dynamic>? data) {
    if (data == null) return 'Please update your profile!';
    return data['biography'] as String? ?? 'Please update your profile!';
  }

  // parses list of art interests and returns it as a list
  static List<String> parseCategories(Map<String, dynamic>? data) {
    if (data == null || data['art_categories'] == null) return [];
    
    //cast to List<dynamic> then to string
    final list = data['art_categories'] as List<dynamic>;
    return list.map((e) => e.toString()).toList();
  }
}