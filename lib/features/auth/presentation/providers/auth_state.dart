import '../../domain/entities/user_entity.dart';
import '../../domain/entities/user_role.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

final class Authenticating extends AuthState {
  const Authenticating();
}

final class OtpSent extends AuthState {
  final String phone;
  const OtpSent({required this.phone});
}

final class ProfileIncomplete extends AuthState {
  final UserEntity user;
  const ProfileIncomplete({required this.user});
}

final class Authenticated extends AuthState {
  final UserEntity user;
  final UserRole activeRole;
  const Authenticated({required this.user, required this.activeRole});
}

final class AuthError extends AuthState {
  final String message;
  const AuthError({required this.message});
}
