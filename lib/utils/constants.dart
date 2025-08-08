import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1976D2);
  static const Color secondary = Color(0xFF42A5F5);
  static const Color accent = Color(0xFF2196F3);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF57C00);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color divider = Color(0xFFBDBDBD);
}

class AppTextStyles {
  static const TextStyle headline1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle headline2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle headline3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    color: AppColors.textSecondary,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    color: AppColors.textSecondary,
  );
}

class AppSizes {
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 12.0;
  static const double radiusXLarge = 16.0;
  
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
}

class AppStrings {
  // App
  static const String appName = 'VGNTECECONNECT';
  static const String appDescription = 'Alumni-Student Networking Platform';
  
  // Authentication
  static const String signIn = 'Sign In';
  static const String signUp = 'Sign Up';
  static const String signOut = 'Sign Out';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String dontHaveAccount = "Don't have an account? ";
  static const String alreadyHaveAccount = 'Already have an account? ';
  
  // Profile
  static const String fullName = 'Full Name';
  static const String collegeId = 'College ID';
  static const String phone = 'Phone Number';
  static const String branch = 'Branch';
  static const String yearOfStudy = 'Year of Study';
  static const String yearOfGraduation = 'Year of Graduation';
  static const String currentCompany = 'Current Company';
  static const String position = 'Position';
  static const String cgpa = 'CGPA';
  static const String profilePhoto = 'Profile Photo';
  static const String editProfile = 'Edit Profile';
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  
  // Jobs
  static const String jobs = 'Jobs';
  static const String postJob = 'Post Job';
  static const String applyJob = 'Apply for Job';
  static const String jobTitle = 'Job Title';
  static const String companyName = 'Company Name';
  static const String jobDescription = 'Job Description';
  static const String requirements = 'Requirements';
  static const String location = 'Location';
  static const String salaryRange = 'Salary Range';
  static const String applicationDeadline = 'Application Deadline';
  static const String postedBy = 'Posted by';
  static const String apply = 'Apply';
  static const String applied = 'Applied';
  static const String applications = 'Applications';
  
  // Achievements
  static const String achievements = 'Achievements';
  static const String addAchievement = 'Add Achievement';
  static const String achievementTitle = 'Achievement Title';
  static const String achievementDescription = 'Description';
  static const String achievementType = 'Type';
  static const String recognitionLevel = 'Recognition Level';
  static const String dateAchieved = 'Date Achieved';
  static const String supportingDocuments = 'Supporting Documents';
  
  // Courses
  static const String courses = 'Course Recommendations';
  static const String addCourse = 'Add Course';
  static const String courseName = 'Course Name';
  static const String provider = 'Provider';
  static const String courseDescription = 'Description';
  static const String targetAudience = 'Target Audience';
  static const String courseUrl = 'Course URL';
  static const String recommendationReason = 'Why recommend this course?';
  
  // Navigation
  static const String home = 'Home';
  static const String profile = 'Profile';
  static const String search = 'Search';
  static const String notifications = 'Notifications';
  static const String settings = 'Settings';
  
  // Messages
  static const String loading = 'Loading...';
  static const String error = 'Error';
  static const String success = 'Success';
  static const String warning = 'Warning';
  static const String info = 'Information';
  
  // Validation
  static const String requiredField = 'This field is required';
  static const String invalidEmail = 'Please enter a valid email';
  static const String invalidPhone = 'Please enter a valid phone number';
  static const String passwordTooShort = 'Password must be at least 6 characters';
  static const String passwordsDontMatch = 'Passwords do not match';
  static const String invalidCollegeId = 'Please enter a valid college ID';
}

class AppBranches {
  static const List<String> branches = [
    'Computer Science Engineering',
    'Electronics & Communication Engineering',
    'Electrical & Electronics Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Information Technology',
    'Artificial Intelligence & Machine Learning',
    'Data Science',
    'Cyber Security',
    'Biotechnology',
  ];
}

class AppYears {
  static const List<int> studentYears = [1, 2, 3, 4];
  static const List<int> graduationYears = [2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024];
} 