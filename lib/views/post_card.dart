import 'package:flutter/material.dart';

class PostCard extends StatelessWidget {
  final String profileImage;
  final String username;
  final String postImage;
  final String caption;
  final int dislikes;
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
    required this.dislikes,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 35, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(backgroundImage: NetworkImage(profileImage)),
            title: TextButton(
              style: TextButton.styleFrom(
                alignment: Alignment.centerLeft,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              child: Text(username),
              onPressed: () {},
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {},
            ),
          ),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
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
                const SizedBox(width: 10),

                IconButton(
                  icon: const Icon(Icons.thumb_down_outlined),
                  onPressed: () {},
                ),
                const SizedBox(width: 4),
                Text('$dislikes'),
                const SizedBox(width: 10),

                IconButton(
                  icon: const Icon(Icons.comment_outlined),
                  onPressed: () {},
                ),
                Text('$comments'),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () {},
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
                    text: '$username ',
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
