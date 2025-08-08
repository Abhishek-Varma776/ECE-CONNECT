import 'user_model.dart';

class Job {
  final String id;
  final String postedBy;
  final String companyName;
  final String jobTitle;
  final String jobDescription;
  final String? requirements;
  final String? location;
  final String? salaryRange;
  final DateTime? applicationDeadline;
  final bool isActive;
  final DateTime createdAt;
  final User? postedByUser; // For displaying poster info

  Job({
    required this.id,
    required this.postedBy,
    required this.companyName,
    required this.jobTitle,
    required this.jobDescription,
    this.requirements,
    this.location,
    this.salaryRange,
    this.applicationDeadline,
    this.isActive = true,
    required this.createdAt,
    this.postedByUser,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'],
      postedBy: json['posted_by'],
      companyName: json['company_name'],
      jobTitle: json['job_title'],
      jobDescription: json['job_description'],
      requirements: json['requirements'],
      location: json['location'],
      salaryRange: json['salary_range'],
      applicationDeadline: json['application_deadline'] != null
          ? DateTime.parse(json['application_deadline'])
          : null,
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
      postedByUser: json['posted_by_user'] != null
          ? User.fromJson(json['posted_by_user'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'posted_by': postedBy,
      'company_name': companyName,
      'job_title': jobTitle,
      'job_description': jobDescription,
      'requirements': requirements,
      'location': location,
      'salary_range': salaryRange,
      'application_deadline': applicationDeadline?.toIso8601String(),
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Job copyWith({
    String? id,
    String? postedBy,
    String? companyName,
    String? jobTitle,
    String? jobDescription,
    String? requirements,
    String? location,
    String? salaryRange,
    DateTime? applicationDeadline,
    bool? isActive,
    DateTime? createdAt,
    User? postedByUser,
  }) {
    return Job(
      id: id ?? this.id,
      postedBy: postedBy ?? this.postedBy,
      companyName: companyName ?? this.companyName,
      jobTitle: jobTitle ?? this.jobTitle,
      jobDescription: jobDescription ?? this.jobDescription,
      requirements: requirements ?? this.requirements,
      location: location ?? this.location,
      salaryRange: salaryRange ?? this.salaryRange,
      applicationDeadline: applicationDeadline ?? this.applicationDeadline,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      postedByUser: postedByUser ?? this.postedByUser,
    );
  }
} 