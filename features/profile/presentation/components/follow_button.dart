/* 

FOLLOW BUTTON

This is a follow / unfollw button

--------------------------------------------------------------------------------

To use this Widget you need:

- a function ( e.g. toggleFollow() ),
- isFollowing: ( e.g. false -> then we show follow button instead of unfollow button)

*/

import 'package:flutter/material.dart';

class FollowButton extends StatelessWidget {
  final void Function()? onPressed;
  final bool isFollowing;
  const FollowButton({
    super.key,
    required this.onPressed,
    required this.isFollowing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: MaterialButton(
          padding: EdgeInsets.all(16),
          onPressed: onPressed,
          color:
              isFollowing ? Theme.of(context).colorScheme.primary : Colors.blue,
          child: Text(
            isFollowing ? 'Unfollow' : 'Follow',
            style: TextStyle(color: Theme.of(context).colorScheme.secondary),
          ),
        ),
      ),
    );
  }
}
