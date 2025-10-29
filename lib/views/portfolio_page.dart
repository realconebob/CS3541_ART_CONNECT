import 'package:art_connect/interfaces/artist_interface.dart';
import 'package:art_connect/interfaces/database_interface.dart';
import 'package:art_connect/models/flutterfire_dbi.dart';
import 'package:art_connect/models/security.dart';
import 'package:art_connect/shared.dart';
import 'package:flutter/material.dart';

// TODO: Come back to this once IPost is done

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  DBI database = FlutterFireDBI();
  IArtist _artist;

  _PortfolioPageState();

  @override
  Widget build(BuildContext context) {
    bool onCurrentPortfolio = (castOrExcept<IArtist>(Security().getCurrentUser).getArtistId == _artist.getArtistId);

    return Column(
      children: [
        Row(children: [
          FloatingActionButton(
            onPressed: (onCurrentPortfolio) ? null /*goToSettings()*/ : null, /* TODO: Replace */
            child: CircleAvatar()
          ),
          Spacer(),
          Text(_artist.getUsername),
        ],),

        // DM Button. Will show or hide depending on whether this is the current user's portfolio or not
        (onCurrentPortfolio)
          ? SizedBox.shrink()
          : FilledButton(
            onPressed: openMessagePage(_artistId) /* TODO: Replace */,
            child: const Text("Send Message")
        ),

        // Grid of a user's posts
        GridView.count(
          crossAxisCount: 4, // TODO: Figure out a way to choose a nice value for this
          children: /* Make this a builder of some type */ database.getImages(_artist),
        ),
      ],
    );
  }

} // End of _PortfolioPageState class