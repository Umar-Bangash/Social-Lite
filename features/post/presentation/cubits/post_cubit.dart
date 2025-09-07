import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_lite/features/post/domain/entities/comment.dart';
import 'package:social_lite/features/storage/domain/storage_repo.dart';
import 'package:social_lite/features/post/domain/entities/post.dart';
import 'package:social_lite/features/post/domain/repo/post_repo.dart';
import 'package:social_lite/features/post/presentation/cubits/post_states.dart';

class PostCubit extends Cubit<PostStates> {
  final PostRepo postRepo;
  final StorageRepo storageRepo;

  PostCubit({required this.postRepo, required this.storageRepo})
    : super(PostsInitital());

  // create a new post
  Future<void> createPost(
    Post post, {
    String? imagePath,
    Uint8List? imageBytes,
  }) async {
    String? imageUrl;
    try {
      // handel image upload for mobile platforms (using file path)
      if (imagePath != null) {
        emit(PostUploading());
        imageUrl = await storageRepo.uploadPostImageMobile(imagePath, post.id);
      }
      // handel image upload for web platforms (using file byte)
      else if (imageBytes != null) {
        emit(PostUploading());
        imageUrl = await storageRepo.uploadPostImageWeb(imageBytes, post.id);
      }
      // give image url to post
      final newPost = post.copyWith(
        imageUrl: imageUrl,
        timeStamp: DateTime.now(),
      );

      // create post in the backend
      await postRepo.createPost(newPost);
      // re-fetch all posts
      await fetchAllPosts();
    } catch (e) {
      emit(PostsError('Failed to create post: $e'));
    }
  }

  // fetch all posts
  Future<void> fetchAllPosts() async {
    try {
      emit(PostsLoading());
      final post = await postRepo.fetchAllPost();
      emit(PostsLoaded(post));
    } catch (e) {
      emit(PostsError('Failed to load post: $e'));
    }
  }

  // delete a post
  Future<void> deletePost(String postId) async {
    try {
      await postRepo.deletePost(postId);

      // Immediately update the state if posts are already loaded
      if (state is PostsLoaded) {
        final currentPosts = (state as PostsLoaded).posts;
        final updatedPosts =
            currentPosts.where((post) => post.id != postId).toList();
        emit(PostsLoaded(updatedPosts));
      } else {
        // fallback: reload from Firestore
        await fetchAllPosts();
      }
    } catch (e) {
      emit(PostsError('Failed to delete post: $e'));
    }
  }

  // toggle like on past
  Future<void> toggleLikePost(String postId, String userId) async {
    try {
      await postRepo.toggleLikePost(postId, userId);
    } catch (e) {
      emit(PostsError('Falied to toggle like: $e'));
    }
  }

  // add a comment to post
  Future<void> addComment(String postId, Comment comment) async {
    try {
      await postRepo.addComment(postId, comment);
      await fetchAllPosts();
    } catch (e) {
      PostsError('Falied to add comment $e');
    }
  }

  // delete a comment from post
  Future<void> deleteComment(String postId, String commentId) async {
    try {
      await postRepo.deleteComment(postId, commentId);
      await fetchAllPosts();
    } catch (e) {
      throw Exception('Falied to delete comment $e');
    }
  }
}
