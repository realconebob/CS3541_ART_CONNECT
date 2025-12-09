import 'package:flutter_test/flutter_test.dart';
import 'package:art_connect/utils/profile_parser.dart';

void main() {
  group('ProfileParser Logic', () {
    
    // name parsing
    test('parseUsername returns default when data is null or missing', () {
      // case1: NULL
      expect(ProfileParser.parseUsername(null), 'New Artist');
      
      // case2 : empty 
      expect(ProfileParser.parseUsername({}), 'New Artist');
      
      // case 3: valid dataa
      expect(ProfileParser.parseUsername({'username': 'Picasso'}), 'Picasso');
    });

    // bio parsing
    test('parseBio returns default message when bio is missing', () {
      expect(ProfileParser.parseBio({}), 'Please update your profile!');
      expect(ProfileParser.parseBio({'biography': 'I love painting'}), 'I love painting');
    });

    // category parsing
    test('parseCategories handles list conversion correctly', () {
      //case1:  lsit is valid
      final data = {
        'art_categories': ['Ceramics', 'Textile Art']
      };
      final result = ProfileParser.parseCategories(data);
      
      expect(result.length, 2);
      expect(result.first, 'Ceramics');

      // case2:  NULL data returns empty list
      expect(ProfileParser.parseCategories(null), isEmpty);
    });
  });
}