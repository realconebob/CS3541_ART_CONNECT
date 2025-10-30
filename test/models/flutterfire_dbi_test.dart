import 'package:art_connect/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/image_interface.dart';

class BasicArtist implements IArtist {
  final String _id;

  BasicArtist(this._id);
  @override String get getArtistId => _id;

  @override String get getBiography => throw UnimplementedError();
  @override IImage get getProfilePicture => throw UnimplementedError();
  @override String get getUsername => throw UnimplementedError();
}

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  await Firebase.initializeApp();
  // RAAAAAAAAAAAAAAHHHHHHHHHHHHHHHHHHHHHHHHHH IT WORKS

  group("Pushing data to firebase", () {
    test("Add artist to blocked user list", () {
      const String id1 = "artist1", id2 = "artist2";
      IArtist artist1 = BasicArtist(id1), artist2 = BasicArtist(id2);
      DBI db = FlutterFireDBI.getInstance;

      db.addBlocked([artist2], target: artist1);
      // List<IArtist>? blocked = db.getBlocked(target: artist1);
      // expect(blocked != null, true);

      // if(blocked == null) return; // Makes the compiler happy
      // expect(id2, blocked[0].getArtistId);
    });
  });
}
