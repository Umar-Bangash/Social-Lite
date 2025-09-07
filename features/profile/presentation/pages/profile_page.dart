import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_lite/features/auth/domain/entities/app_user.dart';
import 'package:social_lite/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_lite/features/post/presentation/components/post_tile.dart';
import 'package:social_lite/features/post/presentation/cubits/post_cubit.dart';
import 'package:social_lite/features/post/presentation/cubits/post_states.dart';
import 'package:social_lite/features/profile/presentation/components/bio_box.dart';
import 'package:social_lite/features/profile/presentation/components/follow_button.dart';
import 'package:social_lite/features/profile/presentation/components/profile_stats.dart';
import 'package:social_lite/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:social_lite/features/profile/presentation/cubits/profile_states.dart';
import 'package:social_lite/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:social_lite/features/profile/presentation/pages/follower_page.dart';

class ProfilePage extends StatefulWidget {
  final String uid;
  const ProfilePage({super.key, required this.uid});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // cubits
  late final authCubit = context.read<AuthCubit>();
  late final profileCubit = context.read<ProfileCubit>();

  // current user
  late AppUser? currentUser = authCubit.currentUser;

  // on start up
  @override
  void initState() {
    profileCubit.fetchUserProfile(widget.uid);
    super.initState();
  }

  /*
  FOLLOW ,
  UN FOLLOW 
  */
  void followButtonPressed() {
    final profileState = profileCubit.state;
    if (profileState is! ProfileLoaded) {
      return;
    }
    final profileUser = profileState.profileUser;
    final isFollowing = profileUser.followers.contains(currentUser!.uid);

    // optimistically update UI
    setState(() {
      if (isFollowing) {
        profileUser.followers.remove(currentUser!.uid);
      } else {
        profileUser.followers.add(currentUser!.uid);
      }
    });

    // perform actual toggle in cubit
    profileCubit.toggleFollow(currentUser!.uid, widget.uid).catchError((error) {
      // revert update if there's an error
      setState(() {
        if (isFollowing) {
          profileUser.followers.add(currentUser!.uid);
        } else {
          profileUser.followers.remove(currentUser!.uid);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isOwnProfile = (widget.uid == currentUser!.uid);

    return BlocBuilder<ProfileCubit, ProfileStates>(
      builder: (context, state) {
        if (state is ProfileLoaded) {
          final user = state.profileUser;

          return Scaffold(
            appBar: AppBar(
              title: Text(user.name),
              foregroundColor: Theme.of(context).colorScheme.primary,
              actions: [
                if (isOwnProfile)
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditProfilePage(user: user),
                        ),
                      );
                    },
                    icon: Icon(Icons.settings),
                  ),
              ],
            ),
            body: ListView(
              children: [
                Center(
                  child: Text(
                    user.email,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 25),

                // profile image
                Container(
                  height: 150,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.hardEdge,
                  child:
                      (user.profileImageUrl.isNotEmpty)
                          ? Image.network(
                            user.profileImageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.person,
                                size: 72,
                                color: Theme.of(context).colorScheme.primary,
                              );
                            },
                          )
                          : Icon(
                            Icons.person,
                            size: 72,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                ),
                const SizedBox(height: 20),

                // profile stats with post count from PostCubit
                BlocBuilder<PostCubit, PostStates>(
                  builder: (context, postState) {
                    int postCount = 0;
                    if (postState is PostsLoaded) {
                      postCount =
                          postState.posts
                              .where((post) => post.userId == widget.uid)
                              .length;
                    }
                    return ProfileStats(
                      postCount: postCount,
                      followerCount: user.followers.length,
                      followingCount: user.following.length,
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => FollowerPage(
                                    followers: user.followers,
                                    following: user.following,
                                  ),
                            ),
                          ),
                    );
                  },
                ),

                const SizedBox(height: 25),

                // follow button (only for others)
                if (!isOwnProfile)
                  FollowButton(
                    onPressed: followButtonPressed,
                    isFollowing: user.followers.contains(currentUser!.uid),
                  ),

                const SizedBox(height: 25),

                // bio section
                Padding(
                  padding: const EdgeInsets.only(left: 25.0),
                  child: Row(
                    children: [
                      Text(
                        'Bio',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                BioBox(text: user.bio),

                const SizedBox(height: 25),

                // posts section
                Padding(
                  padding: const EdgeInsets.only(left: 25.0),
                  child: Row(
                    children: [
                      Text(
                        'Posts',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                BlocBuilder<PostCubit, PostStates>(
                  builder: (context, postState) {
                    if (postState is PostsLoaded) {
                      final userPosts =
                          postState.posts
                              .where((post) => post.userId == widget.uid)
                              .toList();

                      if (userPosts.isEmpty) {
                        return const Center(child: Text('No Posts ... '));
                      }

                      return ListView.builder(
                        itemCount: userPosts.length,
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final post = userPosts[index];
                          return PostTile(
                            post: post,
                            onDeletePressed:
                                () => context.read<PostCubit>().deletePost(
                                  post.id,
                                ),
                          );
                        },
                      );
                    } else if (postState is PostsLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else {
                      return const Center(child: Text('No Posts ... '));
                    }
                  },
                ),
              ],
            ),
          );
        }
        // loading
        else if (state is ProfileLoading) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        } else {
          return const Center(child: Text('No Profile found...'));
        }
      },
    );
  }
}
