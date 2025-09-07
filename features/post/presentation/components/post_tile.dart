import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_lite/features/auth/domain/entities/app_user.dart';
import 'package:social_lite/features/auth/presentation/components/my_textfield.dart';
import 'package:social_lite/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:social_lite/features/post/domain/entities/comment.dart';
import 'package:social_lite/features/post/domain/entities/post.dart';
import 'package:social_lite/features/post/presentation/components/comment_tile.dart';
import 'package:social_lite/features/post/presentation/cubits/post_cubit.dart';
import 'package:social_lite/features/post/presentation/cubits/post_states.dart';
import 'package:social_lite/features/profile/domain/entities/profile_user.dart';
import 'package:social_lite/features/profile/presentation/cubits/profile_cubit.dart';
import 'package:social_lite/features/profile/presentation/pages/profile_page.dart';

class PostTile extends StatefulWidget {
  final Post post;
  final void Function()? onDeletePressed;
  const PostTile({
    super.key,
    required this.post,
    required this.onDeletePressed,
  });

  @override
  State<PostTile> createState() => _PostTileState();
}

class _PostTileState extends State<PostTile> {
  //  cubits
  late final postCubit = context.read<PostCubit>();
  late final profileCubit = context.read<ProfileCubit>();

  bool isOwnPost = false;

  // current User
  AppUser? currentUser;

  // post User
  ProfileUser? postUser;

  //on start up
  @override
  void initState() {
    super.initState();

    getCurrentUser();
    fetchPostUser();
  }

  void getCurrentUser() {
    final authCubit = context.read<AuthCubit>();
    currentUser = authCubit.currentUser;
    isOwnPost = (widget.post.userId == currentUser!.uid);
  }

  Future<void> fetchPostUser() async {
    final fetchUser = await profileCubit.getUserProfile(widget.post.userId);
    if (fetchUser != null) {
      setState(() {
        postUser = fetchUser;
      });
    }
  }

  /* 
  
  L I K E S  
  
  */
  // user tap like button
  void toggleLikePost() {
    // current like status
    final isLiked = widget.post.likes.contains(currentUser!.uid);

    // optimistically like & update UI ...
    // its for solving when tap on like the whole UI got update ... now solve
    setState(() {
      if (isLiked) {
        widget.post.likes.remove(currentUser!.uid); // un-like
      } else {
        widget.post.likes.add(currentUser!.uid); // like
      }
    });
    // update likes
    postCubit.toggleLikePost(widget.post.id, currentUser!.uid).catchError((
      error,
    ) {
      // if there's an error revert back to original values
      setState(() {
        if (isLiked) {
          widget.post.likes.add(currentUser!.uid); // revert un-like
        } else {
          widget.post.likes.remove(currentUser!.uid); // revert like
        }
      });
    });
  }

  /* 
  
  C O M M E N T S  
  
  */

  // comment text Controller
  final commentTextController = TextEditingController();

  // open comment box ... to type comment
  void openNewCommentBox() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            content: MyTextfield(
              controller: commentTextController,
              hintText: 'Type a comment',
              obscureText: false,
            ),
            actions: [
              // cancel button
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('cancel'),
              ),
              // save button
              TextButton(
                onPressed: () {
                  addComment();
                  Navigator.of(context).pop();
                },
                child: Text('save'),
              ),
            ],
          ),
    );
  }

  void addComment() {
    // create a new comment
    final newComment = Comment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      postId: widget.post.id,
      userId: currentUser!.uid,
      userName: currentUser!.name,
      text: commentTextController.text,
      timestamp: DateTime.now(),
    );

    // add comment using cubit
    if (commentTextController.text.isNotEmpty) {
      postCubit.addComment(widget.post.id, newComment);
    }
  }

  @override
  void dispose() {
    super.dispose();
    commentTextController.dispose();
  }

  // show options for deletion
  void showOptions() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Post?'),
            actions: [
              // cancel button
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('cancel'),
              ),
              // delete button
              TextButton(
                onPressed: () {
                  widget.onDeletePressed!();
                  Navigator.of(context).pop();
                },
                child: const Text('delete'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.secondary,

      child: Column(
        children: [
          GestureDetector(
            onTap:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(uid: widget.post.userId),
                  ),
                ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 10,
              ),
              // Top sections: profile pic / name / deltet button
              child: Row(
                children: [
                  // profile image
                  postUser?.profileImageUrl != null
                      ? CachedNetworkImage(
                        imageUrl: postUser!.profileImageUrl,
                        errorWidget:
                            (context, url, error) => const Icon(Icons.person),
                        imageBuilder:
                            (context, imageProvider) => Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                  image: imageProvider,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                      )
                      : Icon(Icons.person, size: 25),
                  const SizedBox(width: 12),
                  // user name
                  Text(
                    widget.post.userName,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Spacer(),
                  // delete button ... show only if this is own post ... !!
                  if (isOwnPost)
                    IconButton(
                      onPressed: showOptions,
                      icon: Icon(Icons.delete),
                    ),
                ],
              ),
            ),
          ),
          // post image ... !!
          CachedNetworkImage(
            imageUrl: widget.post.imageUrl,
            height: 430,
            width: double.maxFinite,
            fit: BoxFit.cover,
            placeholder: (context, url) => const SizedBox(height: 430),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          ),
          // button -> likes / comments and (TimeStamp)
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                SizedBox(
                  width: 50,

                  child: Row(
                    children: [
                      // like button
                      GestureDetector(
                        onTap: toggleLikePost,
                        child: Icon(
                          widget.post.likes.contains(currentUser!.uid)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color:
                              widget.post.likes.contains(currentUser!.uid)
                                  ? Colors.red
                                  : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Lieks count
                      Text(
                        widget.post.likes.length.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // comment button
                GestureDetector(
                  onTap: openNewCommentBox,
                  child: Icon(
                    Icons.comment,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                // comment counts
                Text(
                  widget.post.comments.length.toString(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12,
                  ),
                ),
                Spacer(),
                Text(
                  widget.post.timeStamp.toString(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          // CAPTION
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 14),
            child: Row(
              children: [
                // username
                Text(
                  widget.post.userName,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 12),
                // comment text
                Text(
                  widget.post.text,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0),
            child: Row(
              children: [
                Text('Comments', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          // comment Section
          BlocBuilder<PostCubit, PostStates>(
            builder: (context, state) {
              // LOADED
              if (state is PostsLoaded) {
                final post = state.posts.firstWhere(
                  (post) => (post.id == widget.post.id),
                );

                // handle empty comments *here*
                if (post.comments.isEmpty) {
                  return const SizedBox.shrink(); // show nothing if no comments
                }

                // comment section
                return ListView.builder(
                  itemCount: post.comments.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final comment = post.comments[index];
                    return CommentTile(comment: comment);
                  },
                );
              }

              // LOADING
              if (state is PostUploading) {
                return const Center(child: CircularProgressIndicator());
              }

              // ERROR
              if (state is PostsError) {
                return Center(child: Text(state.message));
              }

              return const Center(child: Text('Something went wrong'));
            },
          ),
        ],
      ),
    );
  }
}
