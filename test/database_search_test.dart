
import 'package:flutter_test/flutter_test.dart';
import 'package:art_connect/models/local_database_for_testing.dart' as db;
import 'package:art_connect/models/database_access.dart';



void main() {

  late db.LocalDatabaseForTesting testDB;
  late DatabaseAccess searcher;


  setUp(() {
  
    testDB = db.LocalDatabaseForTesting();
    
    
    testDB.initLocalData();



    searcher = DatabaseAccess(); 
  });


  test('empty parameters should return all images', () {
  
    
    print('images to return: ${searcher.imagesToReturn}');
    print(testDB.localImages);

    searcher.search('', '', []); 

    print('images to return: ${searcher.imagesToReturn}');
   

    expect(searcher.imagesToReturn, testDB.localImages);
  });
}