import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../services/auth_service.dart';
import '../models/user_model.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateProvider = StreamProvider<sb.AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

final currentUserProvider = FutureProvider<User?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.getCurrentUserProfile();
});

final authNotifierProvider = StateNotifierProvider<AuthNotifier, CustomAuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

class AuthNotifier extends StateNotifier<CustomAuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(CustomAuthState());

  Future<void> signUp({
    required String email,
    required String password,
    required String collegeId,
    required String fullName,
    required String branch,
    required UserType userType,
    String? phone,
    int? yearOfStudy,
    int? yearOfGraduation,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      // Check if college ID is unique
      final isUnique = await _authService.isCollegeIdUnique(collegeId);
      if (!isUnique) {
        state = state.copyWith(
          isLoading: false,
          error: 'College ID already exists',
        );
        return;
      }

      final response = await _authService.signUp(
        email: email,
        password: password,
        collegeId: collegeId,
        fullName: fullName,
        branch: branch,
        userType: userType,
        phone: phone,
        yearOfStudy: yearOfStudy,
        yearOfGraduation: yearOfGraduation,
      );

      if (response.user != null) {
        // Fetch the user profile from the database
        final userProfile = await _authService.getCurrentUserProfile();
        
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: userProfile,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Sign up failed',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final response = await _authService.signIn(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Fetch the user profile from the database
        final userProfile = await _authService.getCurrentUserProfile();
        
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: userProfile,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Sign in failed',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> signOut() async {
    try {
      state = state.copyWith(isLoading: true);
      await _authService.signOut();
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        user: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

class CustomAuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final User? user;
  final String? error;

  CustomAuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.error,
  });

  CustomAuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    User? user,
    String? error,
  }) {
    return CustomAuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      error: error ?? this.error,
    );
  }
}