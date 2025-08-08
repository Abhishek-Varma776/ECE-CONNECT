import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../models/user_model.dart';
// constants not used after Material 3 migration
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class CourseCard extends StatelessWidget {
  final CourseRecommendation course;

  const CourseCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.only(right: 16),
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Recommender Info
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colorScheme.primaryContainer,
                  child: course.recommendedByUser?.profilePhotoUrl != null
                      ? ClipOval(
                          child: Image.network(
                            course.recommendedByUser!.profilePhotoUrl!,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.person,
                                color: colorScheme.onPrimaryContainer,
                                size: 20,
                              );
                            },
                          ),
                        )
                      : Icon(
                          Icons.person,
                          color: colorScheme.onPrimaryContainer,
                          size: 20,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.recommendedByUser?.fullName ?? 'Unknown User',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (course.recommendedByUser != null)
                        Text(
                          course.recommendedByUser!.userType == UserType.alumni ? 'Alumni' : 'Student',
                          style: TextStyle(color: onSurfaceVariant, fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Course Icon and Provider
            Row(
              children: [
                Icon(
                  Icons.book,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'COURSE RECOMMENDATION',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (course.provider != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      course.provider!,
                      style: TextStyle(
                        color: colorScheme.onSecondaryContainer,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),

            // Course Name
            Text(
              course.courseName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),

            // Course Description
            if (course.description != null) ...[
              Text(
                course.description!,
                style: TextStyle(color: onSurfaceVariant, fontSize: 14),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
            ],

            // Target Audience
            if (course.targetAudience != null) ...[
              Row(
                children: [
                  Icon(Icons.people, size: 16, color: Colors.grey[600]),
                  // make color M3
                  // ignore: prefer_const_constructors
                  // (we keep the API but use new color)
                  
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'For: ${course.targetAudience!}',
                      style: TextStyle(color: onSurfaceVariant, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            // Recommendation Reason
            if (course.recommendationReason != null) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb, size: 16, color: Colors.grey[600]),
                  // M3 color
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      course.recommendationReason!,
                      style: TextStyle(color: onSurfaceVariant, fontSize: 12, fontStyle: FontStyle.italic),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            // Posted Date
            Text(
              'Recommended ${DateFormat('MMM dd').format(course.createdAt)}',
              style: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.8), fontSize: 11),
            ),
            const Spacer(),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const Center(child: Text('Course Details Page Coming Soon')),
  ),
);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('View Details'),
                  ),
                ),
                const SizedBox(width: 8),
                if (course.courseUrl != null)
                  IconButton(
                    onPressed: () async {
                      final uri = Uri.parse(course.courseUrl!);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Could not open course URL')),
                        );
                      }
                    },
                    icon: const Icon(Icons.open_in_new),
                    iconSize: 20,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}