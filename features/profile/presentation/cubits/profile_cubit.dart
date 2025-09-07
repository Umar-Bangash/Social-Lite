import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_lite/features/profile/domain/entities/profile_user.dart';
import 'package:social_lite/features/profile/domain/repos/profile_repo.dart';
import 'package:social_lite/features/profile/presentation/cubits/profile_states.dart';
import 'package:social_lite/features/storage/domain/storage_repo.dart';

class ProfileCubit extends Cubit<ProfileStates> {
  final ProfileRepo profileRepo;
  final StorageRepo storageRepo;

  ProfileCubit({required this.profileRepo, required this.storageRepo})
    : super(ProfileInitial());

  // fetch user profile using repo -> useful for loading profile pages
  Future<void> fetchUserProfile(String uid) async {
    try {
      emit(ProfileLoading());

      final user = await profileRepo.fetchUserProfile(uid);

      if (user != null) {
        emit(ProfileLoaded(user));
      } else {
        emit(ProfileError('User not found'));
      }
    } catch (e) {
      emit(ProfileError('Error fetching profile: $e'));
    }
  }

  // return user profile given id -> useful for loading many profiles for posts
  Future<ProfileUser?> getUserProfile(String uid) async {
    final user = await profileRepo.fetchUserProfile(uid);
    return user;
  }

  // update bio and/or profile picture
  Future<void> updateProfile({
    required String uid,
    String? newBio,
    Uint8List? imageWebBytes,
    String? imageMobilePath,
  }) async {
    try {
      emit(ProfileLoading());

      final currentUser = await profileRepo.fetchUserProfile(uid);

      if (currentUser == null) {
        emit(ProfileError('Failed to fetch user for profile update'));
        return;
      }

      // upload image if new one provided
      String imageUrl = currentUser.profileImageUrl;
      if (imageMobilePath != null) {
        final uploaded = await storageRepo.uploadProfileImageMobile(
          imageMobilePath,
          uid,
        );
        if (uploaded != null) imageUrl = uploaded;
      } else if (imageWebBytes != null) {
        final uploaded = await storageRepo.uploadProfileImageWeb(
          imageWebBytes,
          uid,
        );
        if (uploaded != null) imageUrl = uploaded;
      }

      // build updated profile
      final updatedProfile = currentUser.copyWith(
        bio: newBio ?? currentUser.bio,
        profileImageUrl: imageUrl,
      );

      // update Firestore
      await profileRepo.updateProfile(updatedProfile);

      emit(ProfileUpdated(updatedProfile));

      // refresh from Firestore
      await fetchUserProfile(uid);
    } catch (e) {
      emit(ProfileError('Error updating profile: $e'));
    }
  }

  // toggle follow / un-follow
  Future<void> toggleFollow(String currentUserId, String targetUserId) async {
    try {
      await profileRepo.toggleFollow(currentUserId, targetUserId);
    } catch (e) {
      emit(ProfileError('Error toggling follow: $e'));
    }
  }
}
