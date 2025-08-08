import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/user_model.dart';
import 'auth_provider.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

final userNotifierProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  final authService = ref.watch(authServiceProvider);
  final databaseService = ref.watch(databaseServiceProvider);
  return UserNotifier(authService, databaseService);
});

class UserNotifier extends StateNotifier<UserState> {
  final AuthService _authService;
  final DatabaseService _databaseService;

  UserNotifier(this._authService, this._databaseService) : super(UserState());

  Future<void> loadCurrentUser() async {
    try {
      state = state.copyWith(isLoading: true);
      final user = await _authService.getCurrentUserProfile();
      state = state.copyWith(
        isLoading: false,
        currentUser: user,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateProfile({
    required String userId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      await _authService.updateProfile(userId: userId, updates: updates);
      
      // Reload current user
      await loadCurrentUser();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadUsers({UserType? userType, String? branch}) async {
    try {
      state = state.copyWith(isLoading: true);
      final users = await _databaseService.getUsers(userType: userType, branch: branch);
      state = state.copyWith(
        isLoading: false,
        users: users,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> searchUsers(String query) async {
    try {
      state = state.copyWith(isLoading: true);
      final users = await _databaseService.searchUsers(query);
      state = state.copyWith(
        isLoading: false,
        searchResults: users,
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

  void clearSearchResults() {
    state = state.copyWith(searchResults: []);
  }
}

class UserState {
  final bool isLoading;
  final User? currentUser;
  final List<User> users;
  final List<User> searchResults;
  final String? error;

  UserState({
    this.isLoading = false,
    this.currentUser,
    this.users = const [],
    this.searchResults = const [],
    this.error,
  });

  UserState copyWith({
    bool? isLoading,
    User? currentUser,
    List<User>? users,
    List<User>? searchResults,
    String? error,
  }) {
    return UserState(
      isLoading: isLoading ?? this.isLoading,
      currentUser: currentUser ?? this.currentUser,
      users: users ?? this.users,
      searchResults: searchResults ?? this.searchResults,
      error: error ?? this.error,
    );
  }
} 