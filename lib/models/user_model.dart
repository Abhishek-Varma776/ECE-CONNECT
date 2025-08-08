class User {
  final String id;
  final String collegeId;
  final String email;
  final String fullName;
  final String? phone;
  final UserType userType;
  final int? yearOfStudy;
  final int? yearOfGraduation;
  final String branch;
  final String? profilePhotoUrl;
  final String? currentCompany;
  final String? position;
  final double? cgpa;
  final bool isProfileComplete;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.collegeId,
    required this.email,
    required this.fullName,
    this.phone,
    required this.userType,
    this.yearOfStudy,
    this.yearOfGraduation,
    required this.branch,
    this.profilePhotoUrl,
    this.currentCompany,
    this.position,
    this.cgpa,
    this.isProfileComplete = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      collegeId: json['college_id'],
      email: json['email'],
      fullName: json['full_name'],
      phone: json['phone'],
      userType: UserType.values.firstWhere(
        (e) => e.toString().split('.').last == json['user_type'],
        orElse: () => UserType.student,
      ),
      yearOfStudy: json['year_of_study'],
      yearOfGraduation: json['year_of_graduation'],
      branch: json['branch'],
      profilePhotoUrl: json['profile_photo_url'],
      currentCompany: json['current_company'],
      position: json['position'],
      cgpa: json['cgpa']?.toDouble(),
      isProfileComplete: json['is_profile_complete'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'college_id': collegeId,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'user_type': userType.toString().split('.').last,
      'year_of_study': yearOfStudy,
      'year_of_graduation': yearOfGraduation,
      'branch': branch,
      'profile_photo_url': profilePhotoUrl,
      'current_company': currentCompany,
      'position': position,
      'cgpa': cgpa,
      'is_profile_complete': isProfileComplete,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? collegeId,
    String? email,
    String? fullName,
    String? phone,
    UserType? userType,
    int? yearOfStudy,
    int? yearOfGraduation,
    String? branch,
    String? profilePhotoUrl,
    String? currentCompany,
    String? position,
    double? cgpa,
    bool? isProfileComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      collegeId: collegeId ?? this.collegeId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      yearOfGraduation: yearOfGraduation ?? this.yearOfGraduation,
      branch: branch ?? this.branch,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      currentCompany: currentCompany ?? this.currentCompany,
      position: position ?? this.position,
      cgpa: cgpa ?? this.cgpa,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get name => fullName;
}

enum UserType { student, alumni } 