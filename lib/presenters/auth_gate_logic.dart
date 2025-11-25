import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/models/artist.dart';
import 'package:art_connect/models/security.dart';
import 'package:art_connect/views/auth_gate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:art_connect/interfaces/database_interface.dart';


class AuthGateLogic {
  
  AuthGateLogic();
  
  //this gets the user info when the user logs in
  Future<IArtist?> getUserFromLogin(AsyncSnapshot<User?> snapshot) async {

    String? artistId = snapshot.data?.uid;
    print(artistId);
    IArtist artistToReturn = await Artist.artistFromDB(DBI.getInstance, artistId!);
    Security().setCurrentUser = artistToReturn;
     return artistToReturn;
    
}

  
}


