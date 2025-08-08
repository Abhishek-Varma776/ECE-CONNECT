# VGNTECECONNECT - Alumni-Student Networking Platform

A comprehensive Flutter application for connecting Vignan College alumni with current students for job opportunities, mentorship, and networking.

## 🚀 Features

### Phase 1 (MVP) - Core Features

#### Authentication & User Management
- **Dual User Types**: Students (1st-4th year) and Alumni
- **College ID Validation**: Unique college ID verification system
- **Profile Management**: Complete user profiles with photo upload
- **Email Verification**: Secure email-based authentication
- **Profile Auto-Update**: Automatic conversion from student to alumni upon graduation

#### Job Posting & Application System
- **Job Posting**: Alumni can post job opportunities from their companies
- **Job Browsing**: Students can view and filter job postings
- **Application System**: Resume upload and cover letter functionality
- **Application Tracking**: Real-time application status updates
- **Job Management**: Alumni can edit/delete their job postings

#### Achievement Showcase
- **Alumni Achievements**: Professional accomplishments and promotions
- **Student Achievements**: Academic, technical, and extracurricular achievements
- **Achievement Categories**: Academic, technical, sports, cultural, leadership, etc.
- **Document Upload**: Supporting documents for achievements
- **Recognition Levels**: College, state, national level achievements

#### Course Recommendations
- **Alumni Recommendations**: Industry-relevant course suggestions
- **Targeted Recommendations**: Year and branch-specific course advice
- **Course Details**: Provider information and course links
- **Reasoning**: Why specific courses are recommended

### Phase 2 (Enhanced Features)

#### Real-time Messaging
- **In-app Chat**: Direct messaging between alumni and students
- **Real-time Updates**: Instant message delivery
- **Chat History**: Persistent conversation storage
- **User Profiles**: Quick access to user information in chats

#### Admin Dashboard
- **Analytics Overview**: User statistics and engagement metrics
- **User Management**: Admin controls for user accounts
- **Job Management**: Oversight of job postings and applications
- **Data Visualization**: Charts and graphs for insights
- **Quick Actions**: Administrative tools and shortcuts

#### Advanced Features
- **Push Notifications**: Real-time alerts for new jobs and messages
- **Search & Filters**: Advanced search functionality
- **File Management**: Secure document storage and retrieval
- **Analytics**: Detailed usage statistics and reports

## 🛠 Technical Architecture

### Frontend (Flutter)
```
lib/
├── main.dart                 # App entry point and routing
├── models/                   # Data models
│   ├── user_model.dart      # User entity
│   ├── job_model.dart       # Job posting entity
│   ├── achievement_model.dart # Achievement entity
│   └── course_model.dart    # Course recommendation entity
├── screens/                  # UI screens
│   ├── auth/                # Authentication screens
│   ├── home/                # Main home screen
│   ├── profile/             # Profile management
│   ├── jobs/                # Job-related screens
│   ├── chat/                # Messaging screens
│   └── admin/               # Admin dashboard
├── services/                 # Business logic
│   ├── auth_service.dart    # Authentication logic
│   ├── database_service.dart # Database operations
│   └── storage_service.dart # File storage operations
├── providers/                # State management
│   ├── auth_provider.dart   # Authentication state
│   └── user_provider.dart   # User data state
├── widgets/                  # Reusable UI components
│   ├── job_card.dart        # Job display widget
│   ├── achievement_card.dart # Achievement display widget
│   └── course_card.dart     # Course display widget
└── utils/                   # Utilities and constants
    └── constants.dart       # App constants and styling
```

### Backend (Supabase)
- **Authentication**: Supabase Auth with email verification
- **Database**: PostgreSQL with real-time subscriptions
- **Storage**: File storage for resumes, photos, and documents
- **Real-time**: Live updates for messaging and notifications

### Database Schema
- **Users Table**: User profiles and authentication data
- **Jobs Table**: Job postings with company and position details
- **Achievements Table**: User achievements and accomplishments
- **Course Recommendations Table**: Alumni course suggestions
- **Job Applications Table**: Application tracking and status

## 📱 User Interface

### Design System
- **Material Design 3**: Modern, accessible UI components
- **Custom Theme**: VGNTECECONNECT brand colors and styling
- **Responsive Design**: Optimized for mobile devices
- **Accessibility**: Screen reader support and keyboard navigation

### Key Screens
1. **Login/Signup**: Secure authentication with college ID validation
2. **Home Screen**: Four main sections (Jobs, Alumni Achievements, Student Achievements, Courses)
3. **Job Details**: Comprehensive job information with application functionality
4. **Profile Management**: Complete user profile with photo upload
5. **Chat Interface**: Real-time messaging between users
6. **Admin Dashboard**: Analytics and management tools

## 🔧 Setup Instructions

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart SDK
- Android Studio / VS Code
- Supabase account

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd vgnt_ece_connect
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase**
   - Create a new Supabase project
   - Update `lib/main.dart` with your Supabase URL and anon key
   - Set up the database tables using the provided schema

4. **Run the application**
   ```bash
   flutter run
   ```

### Environment Configuration
Update the following in `lib/main.dart`:
```dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
```

## 📊 Database Setup

### Required Tables
Execute the following SQL in your Supabase SQL editor:

```sql
-- Users table
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id VARCHAR UNIQUE NOT NULL,
  email VARCHAR UNIQUE NOT NULL,
  full_name VARCHAR NOT NULL,
  phone VARCHAR,
  user_type VARCHAR CHECK (user_type IN ('student', 'alumni')),
  year_of_study INTEGER,
  year_of_graduation INTEGER,
  branch VARCHAR NOT NULL,
  profile_photo_url VARCHAR,
  current_company VARCHAR,
  position VARCHAR,
  cgpa DECIMAL,
  is_profile_complete BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Jobs table
CREATE TABLE jobs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  posted_by UUID REFERENCES users(id),
  company_name VARCHAR NOT NULL,
  job_title VARCHAR NOT NULL,
  job_description TEXT NOT NULL,
  requirements TEXT,
  location VARCHAR,
  salary_range VARCHAR,
  application_deadline DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Achievements table
CREATE TABLE achievements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  title VARCHAR NOT NULL,
  description TEXT,
  achievement_type VARCHAR,
  date_achieved DATE,
  recognition_level VARCHAR,
  supporting_documents VARCHAR[],
  created_at TIMESTAMP DEFAULT NOW()
);

-- Course recommendations table
CREATE TABLE course_recommendations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  recommended_by UUID REFERENCES users(id),
  course_name VARCHAR NOT NULL,
  provider VARCHAR,
  description TEXT,
  target_audience VARCHAR,
  course_url VARCHAR,
  recommendation_reason TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Job applications table
CREATE TABLE job_applications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id UUID REFERENCES jobs(id),
  applicant_id UUID REFERENCES users(id),
  resume_url VARCHAR,
  cover_letter TEXT,
  application_status VARCHAR DEFAULT 'pending',
  applied_at TIMESTAMP DEFAULT NOW()
);
```

## 🚀 Deployment

### Android Build
```bash
flutter build apk --release
```

### iOS Build
```bash
flutter build ios --release
```

### Web Build
```bash
flutter build web --release
```

## 📈 Future Enhancements

### Phase 3 Features
- **Mentorship Matching**: AI-powered mentor-mentee pairing
- **Company Partnerships**: Direct company integration
- **Web Platform**: Full web version of the application
- **Advanced Analytics**: Machine learning insights
- **Mobile Notifications**: Push notification system
- **Video Calls**: Integrated video conferencing
- **Event Management**: Alumni events and meetups
- **Donation System**: Alumni contribution platform

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👥 Team

- **Developer**: [Your Name]
- **Design**: VGNTECECONNECT Design Team
- **Backend**: Supabase Integration

## 📞 Support

For support and questions:
- Email: support@vgntececonnect.com
- Documentation: [Link to docs]
- Issues: GitHub Issues

---

**VGNTECECONNECT** - Connecting Vignan's past, present, and future. 🎓
