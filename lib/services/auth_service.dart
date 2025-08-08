import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../models/user_model.dart';

class AuthService {
  final sb.SupabaseClient _supabase = sb.Supabase.instance.client;

  // Get current user
  User? get currentUser {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    
    // This would typically fetch from your users table
    // For now, returning null - implement based on your needs
    return null;
  }

  // Sign up with email and password
  Future<sb.AuthResponse> signUp({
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
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'college_id': collegeId,
        'full_name': fullName,
        'branch': branch,
        'user_type': userType.toString().split('.').last,
        'phone': phone,
        'year_of_study': yearOfStudy,
        'year_of_graduation': yearOfGraduation,
      },
    );

    if (response.user != null) {
      // Create user profile in users table
      await _createUserProfile(response.user!, {
        'college_id': collegeId,
        'full_name': fullName,
        'branch': branch,
        'user_type': userType.toString().split('.').last,
        'phone': phone,
        'year_of_study': yearOfStudy,
        'year_of_graduation': yearOfGraduation,
      });
    }

    return response;
  }

  // Sign in with email and password
  Future<sb.AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Create user profile in users table
  Future<void> _createUserProfile(sb.User user, Map<String, dynamic> profileData) async {
    await _supabase.from('users').insert({
      'id': user.id,
      'college_id': profileData['college_id'],
      'email': user.email,
      'full_name': profileData['full_name'],
      'branch': profileData['branch'],
      'user_type': profileData['user_type'],
      'phone': profileData['phone'],
      'year_of_study': profileData['year_of_study'],
      'year_of_graduation': profileData['year_of_graduation'],
      'is_profile_complete': false,
    });
  }

  // Update user profile
  Future<void> updateProfile({
    required String userId,
    required Map<String, dynamic> updates,
  }) async {
    await _supabase
        .from('users')
        .update(updates)
        .filter('id', 'eq', userId);
  }

  // Check if college ID is unique
  Future<bool> isCollegeIdUnique(String collegeId) async {
    try {
      await _supabase
          .from('users')
          .select('id')
          .filter('college_id', 'eq', collegeId)
          .single();
      
      return false; // College ID exists
    } catch (e) {
      return true; // College ID is unique
    }
  }

  // Get user profile by ID
  Future<User?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select('*')
          .filter('id', 'eq', userId)
          .single();
      
      return User.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  // Get current user profile
  Future<User?> getCurrentUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    
    return await getUserProfile(user.id);
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  // Update password
  Future<void> updatePassword(String newPassword) async {
    await _supabase.auth.updateUser(
      sb.UserAttributes(password: newPassword),
    );
  }

  // Stream of auth state changes
  Stream<sb.AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}