import 'package:social_lite/features/profile/domain/entities/profile_user.dart';

abstract class ProfileStates {}

// initial
class ProfileInitial extends ProfileStates {}

// loading...
class ProfileLoading extends ProfileStates {}

// loaded
class ProfileLoaded extends ProfileStates {
  final ProfileUser profileUser;

  ProfileLoaded(this.profileUser);
}

// error
class ProfileError extends ProfileStates {
  final String message;

  ProfileError(this.message);
}

// updated (optional: when profile update succeeds)
class ProfileUpdated extends ProfileStates {
  final ProfileUser profile;

  ProfileUpdated(this.profile);
}
