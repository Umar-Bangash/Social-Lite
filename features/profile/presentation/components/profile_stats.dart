/*

This will be displayed on profile pages ....

--------------------------------------------------------------------------------

Nummber of:

- posts
- followers
- following


*/

import 'package:flutter/material.dart';

class ProfileStats extends StatelessWidget {
  final int postCount;
  final int followerCount;
  final int followingCount;
  final void Function()? onTap;
  const ProfileStats({
    super.key,
    required this.postCount,
    required this.followerCount,
    required this.followingCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    var textStyleForCount = TextStyle(
      color: Theme.of(context).colorScheme.inversePrimary,
      fontSize: 18,
    );
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // posts
          Column(
            children: [
              Text(postCount.toString(), style: textStyleForCount),
              const SizedBox(height: 6),
              const Text('Posts'),
            ],
          ),
          const SizedBox(width: 50),
          // followers
          Column(
            children: [
              Text(followerCount.toString(), style: textStyleForCount),
              const SizedBox(height: 6),
              const Text('Follower'),
            ],
          ),
          const SizedBox(width: 50),
          // following
          Column(
            children: [
              Text(followerCount.toString(), style: textStyleForCount),
              const SizedBox(height: 6),
              const Text('Following'),
            ],
          ),
        ],
      ),
    );
  }
}
