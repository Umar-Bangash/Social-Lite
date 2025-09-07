/*

 POST STATES

 */

import 'package:social_lite/features/post/domain/entities/post.dart';

abstract class PostStates {}

// initial
class PostsInitital extends PostStates {}

// loading...
class PostsLoading extends PostStates {}

// uploading..
class PostUploading extends PostStates {}

// error
class PostsError extends PostStates {
  final String message;
  PostsError(this.message);
}

// loaded
class PostsLoaded extends PostStates {
  final List<Post> posts;
  PostsLoaded(this.posts);
}
