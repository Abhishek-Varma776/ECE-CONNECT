import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/achievement_model.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';

import '../../widgets/achievement_card.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  final DatabaseService _databaseService = DatabaseService();
  List<Achievement> _achievements = [];
  List<Achievement> _filteredAchievements = [];
  bool _isLoading = true;
  UserType? _selectedFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final achievements = await _databaseService.getAchievements();
      setState(() {
        _achievements = achievements;
        _filteredAchievements = achievements;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading achievements: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterAchievements() {
    setState(() {
      _filteredAchievements = _achievements.where((achievement) {
        bool matchesFilter = true;
        bool matchesSearch = true;

        // Apply user type filter
        if (_selectedFilter != null) {
          matchesFilter = achievement.user?.userType == _selectedFilter;
        }

        // Apply search filter
        if (_searchQuery.isNotEmpty) {
          final userFullName = achievement.user?.fullName;
          matchesSearch = achievement.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                         (achievement.description != null && achievement.description!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
                         (userFullName != null && userFullName.toLowerCase().contains(_searchQuery.toLowerCase()));
        }

        return matchesFilter && matchesSearch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: Column(
        children: [
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search achievements...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    _searchQuery = value;
                    _filterAchievements();
                  },
                ),
                const SizedBox(height: 16),
                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedFilter == null,
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = null;
                          });
                          _filterAchievements();
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Students'),
                        selected: _selectedFilter == UserType.student,
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = UserType.student;
                          });
                          _filterAchievements();
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Alumni'),
                        selected: _selectedFilter == UserType.alumni,
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = UserType.alumni;
                          });
                          _filterAchievements();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Achievements List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredAchievements.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.emoji_events_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No achievements found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try adjusting your search or filters',
                              style: TextStyle(
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadAchievements,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: _filteredAchievements.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: AchievementCard(
                                achievement: _filteredAchievements[index],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}