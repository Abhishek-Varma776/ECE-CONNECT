import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/database_service.dart';
import '../../utils/constants.dart';
import '../../models/user_model.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  Map<String, dynamic> _analytics = {};
  List<User> _recentUsers = [];
  List<Map<String, dynamic>> _recentJobs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final databaseService = DatabaseService();
      
      // Load analytics
      final analytics = await databaseService.getAnalytics();
      
      // Load recent users
      final users = await databaseService.getUsers();
      
      // Load recent jobs
      final jobs = await databaseService.getJobs(limit: 5);
      final jobData = jobs.map((job) => {
        'id': job.id,
        'title': job.jobTitle,
        'company': job.companyName,
        'posted_by': job.postedByUser?.fullName ?? 'Unknown',
        'created_at': job.createdAt,
      }).toList();

      setState(() {
        _analytics = analytics;
        _recentUsers = users.take(5).toList().cast<User>();
        _recentJobs = jobData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading dashboard data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Analytics Overview
            Text(
              'Analytics Overview',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Analytics Cards
            Row(
              children: [
                Expanded(
                  child: _buildAnalyticsCard(
                    'Total Users',
                    _analytics['total_users']?.toString() ?? '0',
                    Icons.people,
                    AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildAnalyticsCard(
                    'Total Jobs',
                    _analytics['total_jobs']?.toString() ?? '0',
                    Icons.work,
                    AppColors.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildAnalyticsCard(
                    'Applications',
                    _analytics['total_applications']?.toString() ?? '0',
                    Icons.description,
                    AppColors.success,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildAnalyticsCard(
                    'Active Users',
                    '${(_analytics['total_users'] ?? 0) * 0.8}',
                    Icons.trending_up,
                    AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // User Distribution Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User Distribution',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sections: [
                            PieChartSectionData(
                              value: _recentUsers.where((u) => u.userType == UserType.student).length.toDouble(),
                              title: 'Students',
                              color: AppColors.primary,
                              radius: 60,
                            ),
                            PieChartSectionData(
                              value: _recentUsers.where((u) => u.userType == UserType.alumni).length.toDouble(),
                              title: 'Alumni',
                              color: AppColors.accent,
                              radius: 60,
                            ),
                          ],
                          centerSpaceRadius: 40,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Recent Users
            Text(
              'Recent Users',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recentUsers.length,
                itemBuilder: (context, index) {
                  final user = _recentUsers[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: user.userType == UserType.alumni 
                          ? AppColors.primary 
                          : AppColors.accent,
                      child: user.profilePhotoUrl != null
                          ? ClipOval(
                              child: Image.network(
                                user.profilePhotoUrl!,
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 20,
                                  );
                                },
                              ),
                            )
                          : const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                    title: Text(user.fullName),
                    subtitle: Text('${user.userType == UserType.alumni ? 'Alumni' : 'Student'} • ${user.branch}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: user.userType == UserType.alumni 
                            ? AppColors.primary 
                            : AppColors.accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        user.userType == UserType.alumni ? 'Alumni' : 'Student',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Recent Jobs
            Text(
              'Recent Job Postings',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recentJobs.length,
                itemBuilder: (context, index) {
                  final job = _recentJobs[index];
                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.work,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    title: Text(job['title']),
                    subtitle: Text('${job['company']} • Posted by ${job['posted_by']}'),
                    trailing: Text(
                      '${DateTime.now().difference(job['created_at']).inDays}d ago',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Admin Actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Navigate to user management
                      context.push('/admin/users');
                    },
                    icon: const Icon(Icons.people),
                    label: const Text('Manage Users'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Navigate to job management
                      context.push('/post-job');
                    },
                    icon: const Icon(Icons.work),
                    label: const Text('Manage Jobs'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Navigate to analytics
                      context.push('/admin/analytics');
                    },
                    icon: const Icon(Icons.analytics),
                    label: const Text('Detailed Analytics'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Navigate to settings
                      context.push('/profile');
                    },
                    icon: const Icon(Icons.settings),
                    label: const Text('Settings'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}