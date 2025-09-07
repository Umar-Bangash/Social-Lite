/* 

 Auth States

*/

import 'package:social_lite/features/auth/domain/entities/app_user.dart';

abstract class AuthState {}

// initial
class AuthInitial extends AuthState {}

// loading...
class AuthLoading extends AuthState {}

// Authenticated
class Authenticated extends AuthState {
  final AppUser user;
  Authenticated(this.user);
}

// UnAuthenticated
class UnAuthenticated extends AuthState {}

// Errors
class AuthErrors extends AuthState {
  final String message;
  AuthErrors(this.message);
}
