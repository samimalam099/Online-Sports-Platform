import 'dart:async';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/config/env_config.dart';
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
  final notifier = AuthNotifier(ref.watch(authRepositoryProvider));
  ref.listen<int>(sessionExpiredSignalProvider, (_, __) {
    notifier.handleSessionExpired();
  });
  return notifier;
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
  // Single shared GoogleSignIn instance so GIS initialize() runs only once on Web.
  static GoogleSignIn? _sharedGoogleSignIn;
  StreamSubscription<GoogleSignInAccount?>? _googleUserSub;
  bool _isHandlingGoogleAccount = false;

  static GoogleSignIn _getOrCreateGoogleSignIn() {
    final webClientId = EnvConfig.instance.googleWebClientId;
    final serverClientId = EnvConfig.instance.googleServerClientId;
    return _sharedGoogleSignIn ??= GoogleSignIn(
      clientId: kIsWeb && webClientId.isNotEmpty ? webClientId : null,
      serverClientId: !kIsWeb && serverClientId.isNotEmpty ? serverClientId : null,
      scopes: const ['email', 'profile'],
    );
  }

  /// Registers the web GIS user-change listener once and triggers plugin
  /// initialization so `renderButton` flows work without calling `signIn()`.
  void ensureGoogleSignInInitialized() {
    final googleSignIn = _getOrCreateGoogleSignIn();
    if (!kIsWeb) return;
    _googleUserSub ??= googleSignIn.onCurrentUserChanged.listen(
      (GoogleSignInAccount? account) async {
        if (account == null || _isHandlingGoogleAccount) return;
        await _authenticateGoogleAccount(account);
      },
    );
    // Trigger google_sign_in_web initWithParams before renderButton builds.
    unawaited(googleSignIn.isSignedIn().catchError((_) => false));
  }

  Future<bool> _authenticateGoogleAccount(GoogleSignInAccount account) async {
    _isHandlingGoogleAccount = true;
    state = const Authenticating();
    try {
      final auth = await account.authentication;
      final result = await _repository.loginWithGoogle(
        email: account.email,
        name: account.displayName,
        idToken: auth.idToken,
        photoUrl: account.photoUrl,
      );

      final isSuccess = result.fold<bool>(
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
      return isSuccess;
    } catch (e) {
      state = AuthError(message: 'Google Sign-In failed: $e');
      return false;
    } finally {
      _isHandlingGoogleAccount = false;
    }
  }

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
      final googleSignIn = _getOrCreateGoogleSignIn();
      final account = await googleSignIn.signIn();
      if (account == null) {
        state = const Unauthenticated();
        return false;
      }
      return await _authenticateGoogleAccount(account);
    } catch (e) {
      final errStr = e.toString();
      if (errStr.contains('appClientId != null') || errStr.contains('ClientID not set')) {
        state = const AuthError(
          message: 'Web browser Google Sign-In requires a Web Client ID. Please configure GOOGLE_WEB_CLIENT_ID.',
        );
      } else if (RegExp(r'(?:ApiException|sign_in_failed).*?:\s*7(?:\D|$)').hasMatch(errStr) ||
          errStr.contains('network_error')) {
        state = const AuthError(
          message: 'Network error connecting to Google servers. Check your connection or sign in with Email & Password.',
        );
      } else if (RegExp(r'(?:ApiException|sign_in_failed).*?:\s*10(?:\D|$)').hasMatch(errStr) ||
          errStr.contains('DEVELOPER_ERROR')) {
        state = const AuthError(
          message: 'Google Sign-In configuration error (SHA-1 mismatch). Verify SHA-1 in Firebase Console.',
        );
      } else if (errStr.contains('popup_closed') || errStr.contains('cancelled') || errStr.contains('Canceled')) {
        state = const Unauthenticated();
        return false;
      } else if (errStr.contains('popup_blocked')) {
        state = const AuthError(
          message: 'Google Sign-In popup was blocked by your browser. Please allow popups for this site.',
        );
      } else {
        state = AuthError(message: 'Google Sign-In failed: $e');
      }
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
    try {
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
    } catch (_) {
      state = const Unauthenticated();
    }
  }

  Future<bool> sendOtp(String phone) async {
    state = const Authenticating();
    final result = await _repository.sendOtp(phone);
    return result.fold(
      onSuccess: (_) {
        state = OtpSent(phone: phone);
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
    final curState = state;
    if (curState is Authenticated) {
      final user = curState.user;
      final hasPermission = user.roles.contains(newRole) ||
          user.roles.contains(UserRole.admin);
      if (!hasPermission) {
        state = AuthError(
          message:
              'Your account is not authorized to access the ${newRole.displayName} role.',
        );
        return;
      }
    }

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
    try {
      await _sharedGoogleSignIn?.signOut();
    } catch (_) {}
    await _repository.signOut();
    state = const Unauthenticated();
  }

  @override
  void dispose() {
    _googleUserSub?.cancel();
    super.dispose();
  }

  void setAuthenticated(UserEntity user, {UserRole? activeRole}) {
    state = Authenticated(user: user, activeRole: activeRole ?? user.activeRole);
  }

  void handleSessionExpired() {
    if (state is! Unauthenticated) {
      state = const Unauthenticated();
    }
  }

  void resetError() {
    if (state is AuthError) {
      state = const Unauthenticated();
    }
  }

  void cancelOtpFlow() {
    if (state is OtpSent || state is AuthError) {
      state = const Unauthenticated();
    }
  }
}
