import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Security {
  static final Security _instance = Security._();
  IArtist? _currentUser;

  Security._();
  factory Security() {
    return _instance;
  }

  bool checkAuth(IArtist target) {
    // TODO: Implement this
    return true;
    
  }

  set setCurrentUser(IArtist user) {
  
    _currentUser = user;
  }

  IArtist? get getCurrentUser => _currentUser;
}
