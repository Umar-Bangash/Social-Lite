import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_lite/features/post/domain/entities/comment.dart';
import 'package:social_lite/features/post/domain/entities/post.dart';
import 'package:social_lite/features/post/domain/repo/post_repo.dart';

class FireSupabasePostRepo implements PostRepo {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  // store the posts in a collection called 'posts'
  final CollectionReference postcollection = FirebaseFirestore.instance
      .collection('posts');

  @override
  Future<void> createPost(Post post) async {
    try {
      await postcollection.doc(post.id).set(post.toJson());
    } catch (e) {
      throw Exception('Failed to create post $e');
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    await postcollection.doc(postId).delete();
  }

  @override
  Future<List<Post>> fetchAllPost() async {
    try {
      // get all posts with most recent posts at the top
      final postsSnapshot =
          await postcollection.orderBy('timeStamp', descending: true).get();
      // convert each firestore document from json -> list of post
      final List<Post> allPosts =
          postsSnapshot.docs
              .map((doc) => Post.fromJson(doc.data() as Map<String, dynamic>))
              .toList();
      return allPosts;
    } catch (e) {
      throw Exception('Error fetching posts: $e');
    }
  }

  @override
  Future<List<Post>> fetchPostByUserID(String userId) async {
    try {
      // get posts with this user id
      final postsSnapshot =
          await postcollection.where('userId', isEqualTo: userId).get();
      // convert firestore documents from json ->  list of posts
      final userPosts =
          postsSnapshot.docs
              .map((doc) => Post.fromJson(doc.data() as Map<String, dynamic>))
              .toList();

      return userPosts;
    } catch (e) {
      throw Exception('Error fetching posts: $e');
    }
  }

  @override
  Future<void> toggleLikePost(String postId, String userId) async {
    try {
      // get the post document from firestore
      final postDoc = await postcollection.doc(postId).get();
      if (postDoc.exists) {
        final post = Post.fromJson(postDoc.data() as Map<String, dynamic>);

        // check if user has already like this posts
        final hasLiked = post.likes.contains(userId);

        // update the likes list
        if (hasLiked) {
          post.likes.remove(userId);
        } else {
          post.likes.add(userId);
        }

        // update the post documents with new like list
        await postcollection.doc(postId).update({'likes': post.likes});
      } else {
        throw Exception('Post not found');
      }
    } catch (e) {
      throw Exception('Error: toggling likes $e');
    }
  }

  @override
  Future<void> addComment(String postId, Comment comment) async {
    try {
      // get post document
      final postDoc = await postcollection.doc(postId).get();
      if (postDoc.exists) {
        // convert json object -> post
        final post = Post.fromJson(postDoc.data() as Map<String, dynamic>);
        // add the new comment
        post.comments.add(comment);

        // update the post document in firestore
        await postcollection.doc(postId).update({
          'comments': post.comments.map((comment) => comment.toJson()).toList(),
        });
      } else {
        throw Exception('Post not found');
      }
    } catch (e) {
      throw Exception('Error adding Comment $e');
    }
  }

  @override
  Future<void> deleteComment(String postId, String commnetId) async {
    try {
      // get post document
      final postDoc = await postcollection.doc(postId).get();
      if (postDoc.exists) {
        // convert json object -> post
        final post = Post.fromJson(postDoc.data() as Map<String, dynamic>);
        // add the new comment
        post.comments.removeWhere((comment) => comment.id == commnetId);

        // update the post document in firestore
        await postcollection.doc(postId).update({
          'comments': post.comments.map((comment) => comment.toJson()).toList(),
        });
      } else {
        throw Exception('Post not found');
      }
    } catch (e) {
      throw Exception('Error deleting Comment $e');
    }
  }
}
