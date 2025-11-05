import 'package:flutter/material.dart';

class PostCard extends StatelessWidget {
  final String profileImage;
  final String username;
  final String postImage;
  final String caption;
  final int likes;
  final int comments;

  const PostCard({
    super.key,
    required this.profileImage,
    required this.username,
    required this.postImage,
    required this.caption,
    required this.likes,
    required this.comments,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(15),
      ),
      elevation: 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(backgroundImage: NetworkImage(profileImage)),
            title: Text(
              username,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: const Icon(Icons.more_vert),
          ),

          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(10),
            child: Image.network(
              postImage,
              fit: BoxFit.cover,
              width: double.infinity,
              height: 250,
            ),
          ),

          // post buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.favorite_border),
                  onPressed: () {},
                ),

                const SizedBox(width: 4),
                Text('$likes'),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.comment_outlined),
                  onPressed: () {

                  },
                ),
                Text('$comments'),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () {
                    
                  },
                ),
              ],
            ),
          ),

          //Caption
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 8.0,
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$username',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: caption),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
