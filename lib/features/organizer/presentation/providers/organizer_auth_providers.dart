import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/datasources/organizer_local_data_source.dart';
import '../../data/repositories/organizer_repository_impl.dart';
import '../../domain/entities/organizer_profile.dart';
import '../../domain/repositories/organizer_repository.dart';

final organizerLocalDataSourceProvider = Provider<OrganizerLocalDataSource>((ref) {
  return OrganizerLocalDataSource();
});

final organizerRepositoryProvider = Provider<OrganizerRepository>((ref) {
  final ds = ref.watch(organizerLocalDataSourceProvider);
  final remoteDs = ref.watch(authRemoteDataSourceProvider);
  final authLocalDs = ref.watch(authLocalDataSourceProvider);
  return OrganizerRepositoryImpl(ds, remoteDs, authLocalDs);
});

class OrganizerAuthState {
  final bool isLoading;
  final OrganizerProfile? organizer;
  final String? errorMessage;
  final bool isAuthenticated;

  const OrganizerAuthState({
    this.isLoading = false,
    this.organizer,
    this.errorMessage,
    this.isAuthenticated = false,
  });

  OrganizerAuthState copyWith({
    bool? isLoading,
    OrganizerProfile? organizer,
    String? errorMessage,
    bool? isAuthenticated,
  }) {
    return OrganizerAuthState(
      isLoading: isLoading ?? this.isLoading,
      organizer: organizer ?? this.organizer,
      errorMessage: errorMessage,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class OrganizerAuthNotifier extends StateNotifier<OrganizerAuthState> {
  final OrganizerRepository _repository;
  final Ref _ref;

  OrganizerAuthNotifier(this._repository, this._ref) : super(const OrganizerAuthState()) {
    checkCurrentOrganizerSession();
  }

  Future<void> checkCurrentOrganizerSession() async {
    state = state.copyWith(isLoading: true);
    final user = _ref.read(currentUserProvider);
    if (user != null && (user.activeRole == UserRole.organizer || user.roles.contains(UserRole.organizer))) {
      final profile = _mapUserToOrganizerProfile(user);
      state = state.copyWith(
        isLoading: false,
        organizer: profile,
        isAuthenticated: true,
      );
      return;
    }

    final organizer = await _repository.getCurrentOrganizer();
    if (organizer != null && organizer.role == UserRole.organizer) {
      state = state.copyWith(
        isLoading: false,
        organizer: organizer,
        isAuthenticated: true,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        organizer: null,
        isAuthenticated: false,
      );
    }
  }

  OrganizerProfile _mapUserToOrganizerProfile(UserEntity user) {
    return OrganizerProfile(
      id: user.id,
      fullName: user.name,
      email: user.email ?? '${user.phone}@playxera.local',
      mobileNumber: user.phone,
      organizationName: user.name,
      city: user.city ?? '',
      profilePhotoUrl: user.profileImage,
      isVerified: user.isVerified,
      role: UserRole.organizer,
      createdAt: user.createdAt,
    );
  }

  UserEntity _mapOrganizerToUserEntity(OrganizerProfile profile) {
    return UserEntity(
      id: profile.id,
      name: profile.fullName,
      email: profile.email,
      phone: profile.mobileNumber,
      profileImage: profile.profilePhotoUrl,
      city: profile.city,
      state: 'Rajasthan',
      roles: const [UserRole.organizer],
      activeRole: UserRole.organizer,
      isProfileCompleted: true,
      isVerified: profile.isVerified,
      createdAt: profile.createdAt,
      updatedAt: DateTime.now(),
    );
  }

  void updateStateFromUser(UserEntity? nextUser) {
    if (nextUser != null && (nextUser.activeRole == UserRole.organizer || nextUser.roles.contains(UserRole.organizer))) {
      state = OrganizerAuthState(
        isLoading: false,
        organizer: _mapUserToOrganizerProfile(nextUser),
        isAuthenticated: true,
      );
    } else if (nextUser != null && nextUser.activeRole == UserRole.player) {
      state = const OrganizerAuthState(
        isLoading: false,
        organizer: null,
        isAuthenticated: false,
      );
    }
  }

  Future<bool> signup({
    required String fullName,
    required String email,
    required String mobileNumber,
    required String password,
    required String organizationName,
    required String city,
    String? profilePhotoUrl,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _repository.signupOrganizer(
      fullName: fullName,
      email: email,
      mobileNumber: mobileNumber,
      password: password,
      organizationName: organizationName,
      city: city,
      profilePhotoUrl: profilePhotoUrl,
    );

    return result.fold(
      onSuccess: (organizer) {
        state = state.copyWith(
          isLoading: false,
          organizer: organizer,
          isAuthenticated: true,
        );
        final userEntity = _mapOrganizerToUserEntity(organizer);
        _ref.read(authNotifierProvider.notifier).setAuthenticated(userEntity, activeRole: UserRole.organizer);
        return true;
      },
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          isAuthenticated: false,
        );
        return false;
      },
    );
  }

  Future<bool> login({
    required String emailOrMobile,
    required String password,
    bool rememberMe = true,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _repository.loginOrganizer(
      emailOrMobile: emailOrMobile,
      password: password,
      rememberMe: rememberMe,
    );

    return result.fold(
      onSuccess: (organizer) {
        state = state.copyWith(
          isLoading: false,
          organizer: organizer,
          isAuthenticated: true,
        );
        final userEntity = _mapOrganizerToUserEntity(organizer);
        _ref.read(authNotifierProvider.notifier).setAuthenticated(userEntity, activeRole: UserRole.organizer);
        return true;
      },
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          isAuthenticated: false,
        );
        return false;
      },
    );
  }

  Future<bool> sendPasswordReset(String emailOrMobile) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    final result = await _repository.forgotPassword(emailOrMobile: emailOrMobile);

    return result.fold(
      onSuccess: (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    try {
      await _ref.read(authNotifierProvider.notifier).signOut();
    } catch (_) {}
    state = const OrganizerAuthState(
      isLoading: false,
      organizer: null,
      isAuthenticated: false,
    );
  }
}

final organizerAuthStateProvider =
    StateNotifierProvider<OrganizerAuthNotifier, OrganizerAuthState>((ref) {
  final repo = ref.watch(organizerRepositoryProvider);
  final notifier = OrganizerAuthNotifier(repo, ref);

  ref.listen<UserEntity?>(currentUserProvider, (prev, nextUser) {
    notifier.updateStateFromUser(nextUser);
  });

  return notifier;
});
