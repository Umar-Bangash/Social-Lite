import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:social_lite/features/profile/domain/entities/profile_user.dart';
import 'package:social_lite/features/profile/domain/repos/profile_repo.dart';

class FireAndSupabaseProfileRepo extends ProfileRepo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Future<ProfileUser?> fetchUserProfile(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();

      if (!userDoc.exists || userDoc.data() == null) return null;

      final data = userDoc.data()!;

      // safe access with default empty list if field doesn't exist
      final followers = List<String>.from(data['followers'] ?? []);
      final following = List<String>.from(data['following'] ?? []);

      return ProfileUser(
        uid: uid,
        name: data['name'] ?? '',
        email: data['email'] ?? '',
        bio: data['bio'] ?? '',
        profileImageUrl: data['profileImageUrl'] ?? '',
        followers: followers,
        following: following,
      );
    } catch (e) {
      throw Exception("Failed to fetch user: $e");
    }
  }

  @override
  Future<void> updateProfile(
    ProfileUser updatedProfile, {
    File? newImage,
  }) async {
    try {
      String imageUrl = updatedProfile.profileImageUrl;
      debugPrint(imageUrl);

      if (newImage != null) {
        final uploadedUrl = await uploadProfileImage(
          newImage,
          updatedProfile.uid,
        );
        if (uploadedUrl != null) imageUrl = uploadedUrl;
      }

      await _firestore.collection('users').doc(updatedProfile.uid).update({
        'bio': updatedProfile.bio,
        'profileImageUrl': imageUrl,
        'name': updatedProfile.name,
        'email': updatedProfile.email,
      });
    } catch (e) {
      throw Exception("Failed to update Firestore: $e");
    }
  }

  Future<String?> uploadProfileImage(File file, String uid) async {
    try {
      final path = '$uid/profile.png';

      await _supabase.storage
          .from('files')
          .upload(path, file, fileOptions: const FileOptions(upsert: true));

      return _supabase.storage.from('files').getPublicUrl(path);
    } catch (e) {
      throw Exception("Image upload failed: $e");
    }
  }

  @override
  Future<void> toggleFollow(String currentUid, String targetUid) async {
    try {
      await _firestore.runTransaction((transaction) async {
        final currentRef = _firestore.collection('users').doc(currentUid);
        final targetRef = _firestore.collection('users').doc(targetUid);

        final currentSnap = await transaction.get(currentRef);
        final targetSnap = await transaction.get(targetRef);

        if (!currentSnap.exists || !targetSnap.exists) return;

        final currentData = currentSnap.data() as Map<String, dynamic>;
        final List<String> currentFollowing = List<String>.from(
          currentData['following'] ?? [],
        );

        if (currentFollowing.contains(targetUid)) {
          // 🔹 Unfollow
          transaction.update(currentRef, {
            'following': FieldValue.arrayRemove([targetUid]),
          });
          transaction.update(targetRef, {
            'followers': FieldValue.arrayRemove([currentUid]),
          });
        } else {
          // 🔹 Follow
          transaction.update(currentRef, {
            'following': FieldValue.arrayUnion([targetUid]),
          });
          transaction.update(targetRef, {
            'followers': FieldValue.arrayUnion([currentUid]),
          });
        }
      });
    } catch (e) {
      throw Exception("toggleFollow error: $e");
    }
  }
}
