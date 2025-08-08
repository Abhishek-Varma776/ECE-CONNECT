import 'user_model.dart';

class CourseRecommendation {
  final String id;
  final String recommendedBy;
  final String courseName;
  final String? provider;
  final String? description;
  final String? targetAudience;
  final String? courseUrl;
  final String? recommendationReason;
  final DateTime createdAt;
  final User? recommendedByUser; // For displaying recommender info

  CourseRecommendation({
    required this.id,
    required this.recommendedBy,
    required this.courseName,
    this.provider,
    this.description,
    this.targetAudience,
    this.courseUrl,
    this.recommendationReason,
    required this.createdAt,
    this.recommendedByUser,
  });

  factory CourseRecommendation.fromJson(Map<String, dynamic> json) {
    return CourseRecommendation(
      id: json['id'],
      recommendedBy: json['recommended_by'],
      courseName: json['course_name'],
      provider: json['provider'],
      description: json['description'],
      targetAudience: json['target_audience'],
      courseUrl: json['course_url'],
      recommendationReason: json['recommendation_reason'],
      createdAt: DateTime.parse(json['created_at']),
      recommendedByUser: json['recommended_by_user'] != null
          ? User.fromJson(json['recommended_by_user'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recommended_by': recommendedBy,
      'course_name': courseName,
      'provider': provider,
      'description': description,
      'target_audience': targetAudience,
      'course_url': courseUrl,
      'recommendation_reason': recommendationReason,
      'created_at': createdAt.toIso8601String(),
    };
  }

  CourseRecommendation copyWith({
    String? id,
    String? recommendedBy,
    String? courseName,
    String? provider,
    String? description,
    String? targetAudience,
    String? courseUrl,
    String? recommendationReason,
    DateTime? createdAt,
    User? recommendedByUser,
  }) {
    return CourseRecommendation(
      id: id ?? this.id,
      recommendedBy: recommendedBy ?? this.recommendedBy,
      courseName: courseName ?? this.courseName,
      provider: provider ?? this.provider,
      description: description ?? this.description,
      targetAudience: targetAudience ?? this.targetAudience,
      courseUrl: courseUrl ?? this.courseUrl,
      recommendationReason: recommendationReason ?? this.recommendationReason,
      createdAt: createdAt ?? this.createdAt,
      recommendedByUser: recommendedByUser ?? this.recommendedByUser,
    );
  }
} 