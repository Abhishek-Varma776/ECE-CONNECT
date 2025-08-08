import 'user_model.dart';

class Achievement {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final AchievementType? achievementType;
  final DateTime? dateAchieved;
  final String? recognitionLevel;
  final List<String>? supportingDocuments;
  final DateTime createdAt;
  final User? user; // For displaying user info
  final List<String> likes;

  Achievement({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.achievementType,
    this.dateAchieved,
    this.recognitionLevel,
    this.supportingDocuments,
    required this.createdAt,
    this.user,
    this.likes = const [],
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      description: json['description'],
      achievementType: json['achievement_type'] != null
          ? AchievementType.values.firstWhere(
              (e) => e.toString().split('.').last == json['achievement_type'],
              orElse: () => AchievementType.academic,
            )
          : null,
      dateAchieved: json['date_achieved'] != null
          ? DateTime.parse(json['date_achieved'])
          : null,
      recognitionLevel: json['recognition_level'],
      supportingDocuments: json['supporting_documents'] != null
          ? List<String>.from(json['supporting_documents'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      likes: json['likes'] != null ? List<String>.from(json['likes']) : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'achievement_type': achievementType?.toString().split('.').last,
      'date_achieved': dateAchieved?.toIso8601String(),
      'recognition_level': recognitionLevel,
      'supporting_documents': supportingDocuments,
      'created_at': createdAt.toIso8601String(),
      'likes': likes,
    };
  }

  Achievement copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    AchievementType? achievementType,
    DateTime? dateAchieved,
    String? recognitionLevel,
    List<String>? supportingDocuments,
    DateTime? createdAt,
    User? user,
    List<String>? likes,
  }) {
    return Achievement(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      achievementType: achievementType ?? this.achievementType,
      dateAchieved: dateAchieved ?? this.dateAchieved,
      recognitionLevel: recognitionLevel ?? this.recognitionLevel,
      supportingDocuments: supportingDocuments ?? this.supportingDocuments,
      createdAt: createdAt ?? this.createdAt,
      user: user ?? this.user,
      likes: likes ?? this.likes,
    );
  }

  DateTime get date => dateAchieved ?? createdAt;
}

enum AchievementType {
  academic,
  technical,
  sports,
  cultural,
  leadership,
  research,
  internship,
  certification,
  competition,
  other,
} 