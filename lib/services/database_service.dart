import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../models/user_model.dart';
import '../models/job_model.dart';
import '../models/achievement_model.dart';
import '../models/course_model.dart';

class DatabaseService {
  final sb.SupabaseClient _supabase = sb.Supabase.instance.client;

  // Jobs
  Future<List<Job>> getJobs({int? limit, String? postedBy}) async {
    final query = _supabase
        .from('jobs')
        .select('*, posted_by_user:users(*)');
        
    // Apply filters
    query.eq('is_active', true);
    
    if (postedBy != null) {
      query.eq('posted_by', postedBy);
    }
    
    // Apply modifiers after filters
    query.order('created_at', ascending: false);
    
    if (limit != null) {
      query.limit(limit);
    }

    final response = await query;
    return response.map((json) => Job.fromJson(json)).toList();
  }

  Future<Job?> getJob(String jobId) async {
    try {
      final response = await _supabase
          .from('jobs')
          .select('*, posted_by_user:users(*)')
          .eq('id', jobId)
          .single();
      return Job.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<String> createJob(Job job) async {
    final response = await _supabase
        .from('jobs')
        .insert(job.toJson())
        .select()
        .single();
    
    return response['id'];
  }

  Future<void> updateJob(String jobId, Map<String, dynamic> updates) async {
    await _supabase
        .from('jobs')
        .update(updates)
        .filter('id', 'eq', jobId);
  }

  Future<void> deleteJob(String jobId) async {
    await _supabase
        .from('jobs')
        .delete()
        .match({'id': jobId});
  }

  // Achievements
  Future<List<Achievement>> getAchievements({int? limit, String? userId}) async {
    final query = _supabase
        .from('achievements')
        .select('*, user:users(*)');
        
    // Apply filters
    if (userId != null) {
      query.eq('user_id', userId);
    }
    
    // Apply modifiers after filters
    query.order('created_at', ascending: false);
    
    if (limit != null) {
      query.limit(limit);
    }

    final response = await query;
    return response.map((json) => Achievement.fromJson(json)).toList();
  }

  Future<String> createAchievement(Achievement achievement) async {
    final response = await _supabase
        .from('achievements')
        .insert(achievement.toJson())
        .select()
        .single();
    
    return response['id'];
  }

  Future<void> updateAchievement(String achievementId, Map<String, dynamic> updates) async {
    await _supabase
        .from('achievements')
        .update(updates)
        .filter('id', 'eq', achievementId);
  }

  Future<void> deleteAchievement(String achievementId) async {
    await _supabase
        .from('achievements')
        .delete()
        .filter('id', 'eq', achievementId);
  }

  // Course Recommendations
  Future<List<CourseRecommendation>> getCourseRecommendations({int? limit}) async {
    var query = _supabase
        .from('course_recommendations')
        .select('*, recommended_by_user:users(*)')
        .order('created_at', ascending: false);

    if (limit != null) {
      query = query.limit(limit);
    }

    final response = await query;
    return response.map((json) => CourseRecommendation.fromJson(json)).toList();
  }

  Future<String> createCourseRecommendation(CourseRecommendation course) async {
    final response = await _supabase
        .from('course_recommendations')
        .insert(course.toJson())
        .select()
        .single();
    
    return response['id'];
  }

  // Job Applications
  Future<List<Map<String, dynamic>>> getJobApplications(
      {String? jobId, String? applicantId}) async {
    final query = _supabase
        .from('job_applications')
        .select(
            '*, job:jobs(*), applicant:users(*)');
            
    // Apply filters
    if (jobId != null) {
      query.eq('job_id', jobId);
    }

    if (applicantId != null) {
      query.eq('applicant_id', applicantId);
    }
    
    // Apply modifiers after filters
    query.order('applied_at', ascending: false);

    final response = await query;
    return response;
  }

  Future<String> createJobApplication({
    required String jobId,
    required String applicantId,
    String? resumeUrl,
    String? coverLetter,
  }) async {
    final response = await _supabase
        .from('job_applications')
        .insert({
          'job_id': jobId,
          'applicant_id': applicantId,
          'resume_url': resumeUrl,
          'cover_letter': coverLetter,
          'application_status': 'pending',
        })
        .select()
        .single();
    
    return response['id'];
  }

  Future<void> updateApplicationStatus(String applicationId, String status) async {
    await _supabase
        .from('job_applications')
        .update({'application_status': status})
        .filter('id', 'eq', applicationId);
  }

  // Users
  Future<List<User>> getUsers(
      {UserType? userType, String? branch, int? limit}) async {
    final query = _supabase.from('users').select('*');

    // Apply filters
    if (userType != null) {
      query.eq('user_type', userType.toString().split('.').last);
    }

    if (branch != null) {
      query.eq('branch', branch);
    }
    
    // Apply modifiers after filters
    query.order('created_at', ascending: false);
    
    if (limit != null) {
      query.limit(limit);
    }

    final response = await query;
    return response.map((json) => User.fromJson(json)).toList();
  }

  Future<User?> getUser(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select('*')
          .eq('id', userId)
          .single();
      return User.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  // Search functionality
  Future<List<Job>> searchJobs(String query) async {
    final response = await _supabase
        .from('jobs')
        .select('*, posted_by_user:users(*)')
        .or('job_title.ilike.%$query%,company_name.ilike.%$query%,job_description.ilike.%$query%')
        .eq('is_active', true)
        .order('created_at', ascending: false);
    
    return response.map((json) => Job.fromJson(json)).toList();
  }

  Future<List<User>> searchUsers(String query) async {
    final response = await _supabase
        .from('users')
        .select('*')
        .or('full_name.ilike.%$query%,branch.ilike.%$query%')
        .order('created_at', ascending: false);
    
    return response.map((json) => User.fromJson(json)).toList();
  }
  
  Future<List<Achievement>> searchAchievements(String query) async {
    final response = await _supabase
        .from('achievements')
        .select('*, user:users(*)')
        .or('title.ilike.%$query%,description.ilike.%$query%')
        .order('created_at', ascending: false);
    
    return response.map((json) => Achievement.fromJson(json)).toList();
  }
  
  Future<List<CourseRecommendation>> searchCourseRecommendations(String query) async {
    final response = await _supabase
        .from('course_recommendations')
        .select('*, recommended_by:users(*)')
        .or('course_name.ilike.%$query%,course_provider.ilike.%$query%,description.ilike.%$query%')
        .order('created_at', ascending: false);
    
    return response.map((json) => CourseRecommendation.fromJson(json)).toList();
  }

  // Analytics
  Future<Map<String, dynamic>> getAnalytics() async {
    final jobsCount = await _supabase
        .from('jobs')
        .select('count')
        .single();
    
    final usersCount = await _supabase
        .from('users')
        .select('count')
        .single();
    
    final applicationsCount = await _supabase
        .from('job_applications')
        .select('count')
        .single();
    
    return {
      'total_jobs': jobsCount['count'] ?? 0,
      'total_users': usersCount['count'] ?? 0,
      'total_applications': applicationsCount['count'] ?? 0,
    };
  }
  
  // Chat Messages
  Future<List<Map<String, dynamic>>> getChatMessages(String userId, String otherUserId) async {
    final response = await _supabase
        .from('chat_messages')
        .select('*')
        .or('and(sender_id.eq.$userId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$userId)')
        .order('timestamp', ascending: true);
    
    return response;
  }
  
  Future<String> saveMessage(Map<String, dynamic> message) async {
    final response = await _supabase
        .from('chat_messages')
        .insert(message)
        .select('id')
        .single();
    
    return response['id'];
  }
  
  // Add missing methods for chat functionality
  Future<void> deleteChatMessages(String userId, String otherUserId) async {
    await _supabase
        .from('chat_messages')
        .delete()
        .or('and(sender_id.eq.$userId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$userId)');
  }
  
  Future<void> blockUser(String userId, String blockedUserId) async {
    await _supabase
        .from('blocked_users')
        .insert({
          'user_id': userId,
          'blocked_user_id': blockedUserId,
          'blocked_at': DateTime.now().toIso8601String(),
        });
  }
}