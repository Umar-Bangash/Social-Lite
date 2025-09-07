import 'package:flutter/material.dart';
import 'package:social_lite/features/profile/domain/entities/profile_user.dart';
import 'package:social_lite/features/profile/presentation/pages/profile_page.dart';

class UserTile extends StatelessWidget {
  final ProfileUser user;
  const UserTile({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
      title: Text(user.name),
      subtitle: Text(user.email),
      subtitleTextStyle: TextStyle(
        color: Theme.of(context).colorScheme.primary,
      ),
      trailing: Icon(
        Icons.arrow_forward,
        color: Theme.of(context).colorScheme.primary,
      ),
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (contex) => ProfilePage(uid: user.uid)),
          ),
    );
  }
}
