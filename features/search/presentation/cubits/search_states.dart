import 'package:social_lite/features/profile/domain/entities/profile_user.dart';

abstract class SearchStates {}

// initial
class SearchInitial extends SearchStates {}

// searching / Loading
class SearchLoading extends SearchStates {}

// searched / Loaded
class SearchLoaded extends SearchStates {
  final List<ProfileUser?> users;

  SearchLoaded(this.users);
}

// error
class SearchError extends SearchStates {
  final String message;

  SearchError(this.message);
}
