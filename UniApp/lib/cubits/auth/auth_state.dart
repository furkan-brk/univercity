import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

/// OTP has been sent to email, waiting for code input
class AuthOtpSent extends AuthState {
  final String email;
  final String? detectedUniversity;
  final bool isEduEmail;
  const AuthOtpSent({
    required this.email,
    this.detectedUniversity,
    required this.isEduEmail,
  });
  @override
  List<Object?> get props => [email, detectedUniversity, isEduEmail];
}

/// OTP verified, need username/display_name for new users
class AuthNeedsProfile extends AuthState {
  final String email;
  const AuthNeedsProfile({required this.email});
  @override
  List<Object?> get props => [email];
}

/// Fully authenticated
class AuthAuthenticated extends AuthState {
  final AppUser user;
  const AuthAuthenticated({required this.user});
  @override
  List<Object?> get props => [user];
}

/// Gmail user logged in but needs to link edu.tr email
class AuthNeedsUniversityLink extends AuthState {
  final AppUser user;
  const AuthNeedsUniversityLink({required this.user});
  @override
  List<Object?> get props => [user];
}

class AuthError extends AuthState {
  final String message;
  const AuthError({required this.message});
  @override
  List<Object?> get props => [message];
}

class AuthUnauthenticated extends AuthState {}
