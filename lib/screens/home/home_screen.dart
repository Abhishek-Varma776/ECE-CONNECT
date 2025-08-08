import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/job_card.dart';
import '../../widgets/achievement_card.dart';
import '../../widgets/course_card.dart';
import '../../services/database_service.dart';
import '../../services/notification_service.dart';
import '../../models/job_model.dart';
import '../../models/achievement_model.dart';
import '../../models/course_model.dart';
import '../../models/user_model.dart';

// Add AppSearchDelegate class to handle search functionality
class AppSearchDelegate extends SearchDelegate<String> {
  final DatabaseService databaseService;
  
  AppSearchDelegate(this.databaseService);
  
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder(
      future: _getSearchResults(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
          return const Center(child: Text('No results found'));
        } else {
          final results = snapshot.data as List;
          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              final item = results[index];
              if (item is Job) {
                return JobCard(job: item);
              } else if (item is Achievement) {
                return AchievementCard(achievement: item);
              } else if (item is CourseRecommendation) {
                return CourseCard(course: item);
              }
              return const SizedBox.shrink();
            },
          );
        }
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.length < 3) {
      return Center(child: Text('Type at least 3 characters to search'));
    }
    
    return buildResults(context);
  }

  Future<List<dynamic>> _getSearchResults() async {
    if (query.length < 3) return [];
    
    final jobs = await databaseService.searchJobs(query);
    final achievements = await databaseService.searchAchievements(query);
    final courses = await databaseService.searchCourseRecommendations(query);
    
    return [...jobs, ...achievements, ...courses];
  }
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final NotificationService _notificationService = NotificationService();
  List<Job> _jobs = [];
  List<Achievement> _alumniAchievements = [];
  List<Achievement> _studentAchievements = [];
  List<CourseRecommendation> _courses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load jobs
      final jobs = await _databaseService.getJobs(limit: 5);
      
      // Load achievements (filter by user type)
      final allAchievements = await _databaseService.getAchievements(limit: 10);
      final alumniAchievements = allAchievements.where((a) => 
        a.user?.userType == UserType.alumni).toList();
      final studentAchievements = allAchievements.where((a) => 
        a.user?.userType == UserType.student).toList();
      
      // Load course recommendations
      final courses = await _databaseService.getCourseRecommendations(limit: 5);

      setState(() {
        _jobs = jobs;
        _alumniAchievements = alumniAchievements;
        _studentAchievements = studentAchievements;
        _courses = courses;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(userNotifierProvider).currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: AppSearchDelegate(_databaseService),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              _notificationService.showNotificationSettingsDialog(context);
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  context.go('/profile');
                  break;
                case 'settings':
                  _showSettingsDialog(context);
                  break;
                case 'logout':
                  _signOut();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person),
                    SizedBox(width: 8),
                    Text('Profile'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Sign Out'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Section
                    if (currentUser != null) ...[
                      Text(
                        'Welcome back, ${currentUser.fullName}!',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Stay connected with your Vignan community',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Section 1: Job Posts
                    _buildSectionHeader(
                      'Job Opportunities',
                      Icons.work,
                      () => context.go('/jobs'),
                    ),
                    const SizedBox(height: 8),
                    if (_jobs.isEmpty)
                      _buildEmptyState('No job postings available', Icons.work_off)
                    else
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _jobs.length,
                          itemBuilder: (context, index) {
                            return SizedBox(
                              width: 300,
                              child: JobCard(job: _jobs[index]),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Section 2: Alumni Achievements
                    _buildSectionHeader(
                      'Alumni Achievements',
                      Icons.emoji_events,
                      () {
                        context.go('/achievements');
                      },
                    ),
                    const SizedBox(height: 8),
                    if (_alumniAchievements.isEmpty)
                      _buildEmptyState('No alumni achievements yet', Icons.emoji_events_outlined)
                    else
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _alumniAchievements.length,
                          itemBuilder: (context, index) {
                            return SizedBox(
                              width: 300,
                              child: AchievementCard(
                                achievement: _alumniAchievements[index],
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Section 3: Student Achievements
                    _buildSectionHeader(
                      'Student Achievements',
                      Icons.school,
                      () {
                        context.go('/achievements');
                      },
                    ),
                    const SizedBox(height: 8),
                    if (_studentAchievements.isEmpty)
                      _buildEmptyState('No student achievements yet', Icons.school_outlined)
                    else
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _studentAchievements.length,
                          itemBuilder: (context, index) {
                            return SizedBox(
                              width: 300,
                              child: AchievementCard(
                                achievement: _studentAchievements[index],
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Section 4: Course Recommendations
                    _buildSectionHeader(
                      'Course Recommendations',
                      Icons.book,
                      () {
                        context.go('/courses');
                      },
                    ),
                    const SizedBox(height: 8),
                    if (_courses.isEmpty)
                      _buildEmptyState('No course recommendations yet', Icons.book_outlined)
                    else
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _courses.length,
                          itemBuilder: (context, index) {
                            return SizedBox(
                              width: 300,
                              child: CourseCard(course: _courses[index]),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
      floatingActionButton: currentUser?.userType == UserType.alumni
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/post-job'),
              icon: const Icon(Icons.add),
              label: const Text('Post Job'),
            )
          : null,
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: onTap,
          child: const Text('View All'),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    try {
      await ref.read(authNotifierProvider.notifier).signOut();
      if (mounted) {
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: $e')),
        );
      }
    }
  }
  
  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Notification Settings'),
              onTap: () {
                Navigator.pop(context);
                _showNotificationSettingsDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.color_lens_outlined),
              title: const Text('Appearance'),
              onTap: () {
                Navigator.pop(context);
                _showAppearanceSettingsDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy'),
              onTap: () {
                Navigator.pop(context);
                _showPrivacySettingsDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
              onTap: () {
                Navigator.pop(context);
                _showHelpSupportDialog(context);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  void _showNotificationSettingsDialog(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notification Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Job Alerts'),
              subtitle: const Text('Get notified about new job postings'),
              value: settings.jobAlerts,
              onChanged: (value) async {
                await ref.read(settingsProvider.notifier).updateJobAlerts(value);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification settings updated')),
                  );
                }
              },
            ),
            SwitchListTile(
              title: const Text('Chat Messages'),
              subtitle: const Text('Get notified about new messages'),
              value: settings.chatMessages,
              onChanged: (value) async {
                await ref.read(settingsProvider.notifier).updateChatMessages(value);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification settings updated')),
                  );
                }
              },
            ),
            SwitchListTile(
              title: const Text('Achievement Updates'),
              subtitle: const Text('Get notified about new achievements'),
              value: settings.achievementUpdates,
              onChanged: (value) async {
                await ref.read(settingsProvider.notifier).updateAchievementUpdates(value);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification settings updated')),
                  );
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  void _showAppearanceSettingsDialog(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Appearance Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Theme'),
              subtitle: Text(
                settings.theme == 'system'
                    ? 'System'
                    : settings.theme == 'light'
                        ? 'Light'
                        : 'Dark',
              ),
              trailing: const Icon(Icons.brightness_4),
              onTap: () async {
                // Cycle through: system -> light -> dark -> system
                String newTheme;
                switch (settings.theme) {
                  case 'system':
                    newTheme = 'light';
                    break;
                  case 'light':
                    newTheme = 'dark';
                    break;
                  default:
                    newTheme = 'system';
                }
                await ref.read(settingsProvider.notifier).updateTheme(newTheme);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Theme changed to ${newTheme == 'system' ? 'System' : newTheme == 'light' ? 'Light' : 'Dark'}',
                      ),
                    ),
                  );
                }
              },
            ),
            ListTile(
              title: const Text('Text Size'),
              subtitle: Text(settings.textSize == 'small' ? 'Small' : 
                           settings.textSize == 'medium' ? 'Medium' : 'Large'),
              trailing: const Icon(Icons.text_fields),
              onTap: () async {
                String newTextSize;
                switch (settings.textSize) {
                  case 'small':
                    newTextSize = 'medium';
                    break;
                  case 'medium':
                    newTextSize = 'large';
                    break;
                  default:
                    newTextSize = 'small';
                }
                await ref.read(settingsProvider.notifier).updateTextSize(newTextSize);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Text size changed to ${newTextSize == 'small' ? 'Small' : 
                                         newTextSize == 'medium' ? 'Medium' : 'Large'}')),
                  );
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  void _showPrivacySettingsDialog(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Profile Visibility'),
              subtitle: const Text('Make your profile visible to others'),
              value: settings.profileVisibility,
              onChanged: (value) async {
                await ref.read(settingsProvider.notifier).updateProfileVisibility(value);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Privacy settings updated')),
                  );
                }
              },
            ),
            SwitchListTile(
              title: const Text('Show Online Status'),
              subtitle: const Text('Let others see when you are online'),
              value: settings.showOnlineStatus,
              onChanged: (value) async {
                await ref.read(settingsProvider.notifier).updateShowOnlineStatus(value);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Privacy settings updated')),
                  );
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  void _showHelpSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.contact_support_outlined),
              title: const Text('Contact Support'),
              onTap: () {
                Navigator.pop(context);
                context.go('/contact-support');
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('FAQs'),
              onTap: () {
                Navigator.pop(context);
                context.go('/faqs');
              },
            ),
            ListTile(
              leading: const Icon(Icons.policy_outlined),
              title: const Text('Terms & Policies'),
              onTap: () {
                Navigator.pop(context);
                context.go('/terms-policies');
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}