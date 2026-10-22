import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';

import '../../data/datasources/auth_local_data_source.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSourceImpl(
    secureStorage: ref.watch(secureStorageServiceProvider),
    storageService: ref.watch(storageServiceProvider),
  );
});

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(apiClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
  );
});

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

final currentUserProvider = Provider<UserEntity?>((ref) {
  final state = ref.watch(authNotifierProvider);
  return switch (state) {
    Authenticated(user: final u) => u,
    ProfileIncomplete(user: final u) => u,
    _ => null,
  };
});

final activeRoleProvider = Provider<UserRole?>((ref) {
  final state = ref.watch(authNotifierProvider);
  return switch (state) {
    Authenticated(activeRole: final r) => r,
    _ => null,
  };
});

class AuthNotifier extends StateNotifier<AuthState> {
  Future<bool> loginWithEmail({required String email, required String password}) async {
    state = const Authenticating();
    final result = await _repository.loginWithEmail(email: email, password: password);
    return result.fold(
      onSuccess: (user) {
        if (!user.isProfileCompleted) {
          state = ProfileIncomplete(user: user);
        } else {
          state = Authenticated(user: user, activeRole: user.activeRole);
        }
        return true;
      },
      onFailure: (failure) {
        state = AuthError(message: failure.message);
        return false;
      },
    );
  }

  Future<bool> loginWithGoogle() async {
    state = const Authenticating();
    try {
      final googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );
      final account = await googleSignIn.signIn();
      if (account == null) {
        state = const Unauthenticated();
        return false;
      }

      final auth = await account.authentication;
      final result = await _repository.loginWithGoogle(
        email: account.email,
        name: account.displayName,
        idToken: auth.idToken,
        photoUrl: account.photoUrl,
      );

      return result.fold(
        onSuccess: (user) {
          if (!user.isProfileCompleted) {
            state = ProfileIncomplete(user: user);
          } else {
            state = Authenticated(user: user, activeRole: user.activeRole);
          }
          return true;
        },
        onFailure: (failure) {
          state = AuthError(message: failure.message);
          return false;
        },
      );
    } catch (e) {
      state = AuthError(message: 'Google Sign-In failed: $e');
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
    required String city,
    required String stateName,
    String? organizationName,
    String? specialization,
  }) async {
    state = const Authenticating();
    final result = await _repository.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      role: role,
      city: city,
      state: stateName,
      organizationName: organizationName,
      specialization: specialization,
    );
    return result.fold(
      onSuccess: (user) {
        state = Authenticated(user: user, activeRole: user.activeRole);
        return true;
      },
      onFailure: (failure) {
        state = AuthError(message: failure.message);
        return false;
      },
    );
  }

  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthInitial()) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    final result = await _repository.getCurrentUser();
    result.fold(
      onSuccess: (user) {
        if (user == null) {
          state = const Unauthenticated();
        } else if (!user.isProfileCompleted) {
          state = ProfileIncomplete(user: user);
        } else {
          state = Authenticated(user: user, activeRole: user.activeRole);
        }
      },
      onFailure: (failure) {
        state = const Unauthenticated();
      },
    );
  }

  Future<bool> sendOtp(String phone) async {
    state = const Authenticating();
    // Directly verify and log in without OTP code requirement
    final result = await _repository.verifyOtp(phone: phone, otp: '123456');
    return result.fold(
      onSuccess: (user) {
        if (!user.isProfileCompleted) {
          state = ProfileIncomplete(user: user);
        } else {
          state = Authenticated(user: user, activeRole: user.activeRole);
        }
        return true;
      },
      onFailure: (failure) {
        state = AuthError(message: failure.message);
        return false;
      },
    );
  }

  Future<bool> verifyOtp({required String phone, required String otp}) async {
    state = const Authenticating();
    final result = await _repository.verifyOtp(phone: phone, otp: otp);
    return result.fold(
      onSuccess: (user) {
        if (!user.isProfileCompleted) {
          state = ProfileIncomplete(user: user);
        } else {
          state = Authenticated(user: user, activeRole: user.activeRole);
        }
        return true;
      },
      onFailure: (failure) {
        state = AuthError(message: failure.message);
        return false;
      },
    );
  }

  Future<bool> completeProfile({
    required String name,
    required String city,
    required String stateName,
    required List<UserRole> roles,
    List<String>? preferredSports,
  }) async {
    state = const Authenticating();
    final result = await _repository.completeProfile(
      name: name,
      city: city,
      state: stateName,
      roles: roles,
      preferredSports: preferredSports,
    );
    return result.fold(
      onSuccess: (user) {
        state = Authenticated(user: user, activeRole: user.activeRole);
        return true;
      },
      onFailure: (failure) {
        state = AuthError(message: failure.message);
        return false;
      },
    );
  }

  Future<bool> updateSportProfile({
    required String preferredSport,
    required String primaryPosition,
  }) async {
    final result = await _repository.updateSportProfile(
      preferredSport: preferredSport,
      primaryPosition: primaryPosition,
    );
    return result.fold(
      onSuccess: (user) {
        state = Authenticated(user: user, activeRole: user.activeRole);
        return true;
      },
      onFailure: (failure) {
        state = AuthError(message: failure.message);
        return false;
      },
    );
  }

  Future<void> switchActiveRole(UserRole newRole) async {
    final result = await _repository.switchActiveRole(newRole);
    result.fold(
      onSuccess: (user) {
        state = Authenticated(user: user, activeRole: newRole);
      },
      onFailure: (failure) {
        state = AuthError(message: failure.message);
      },
    );
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = const Unauthenticated();
  }

  void setAuthenticated(UserEntity user, {UserRole? activeRole}) {
    state = Authenticated(user: user, activeRole: activeRole ?? user.activeRole);
  }

  void resetError() {
    if (state is AuthError) {
      state = const Unauthenticated();
    }
  }
}
