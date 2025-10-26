import 'package:art_connect/interfaces/artist_interface.dart';

class Security {
  static final Security _instance = Security._();
  IArtist? _currentUser;

  Security._();
  factory Security() {
    return _instance;
  }

  bool checkAuth(String artistId) {
    throw UnimplementedError();
  }
  static bool checkOtherAuth(IArtist user, String artistId) {
    throw UnimplementedError();
  }

  set setCurrentUser(IArtist user) {
    _currentUser = user;
  }
  IArtist? get getCurrentUser => _currentUser;
}