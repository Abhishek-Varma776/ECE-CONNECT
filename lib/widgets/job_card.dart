import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/job_model.dart';
// constants not used after Material 3 migration
import 'package:intl/intl.dart';

class JobCard extends StatelessWidget {
  final Job job;

  const JobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final onSurfaceVariant = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.only(right: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go('/job/${job.id}'),
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Company and Posted By
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                    child: Icon(
                      Icons.business,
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
                        job.companyName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (job.postedByUser != null)
                        Text(
                          'Posted by ${job.postedByUser!.fullName}',
                            style: TextStyle(
                              color: onSurfaceVariant,
                              fontSize: 12,
                            ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Job Title
            Text(
              job.jobTitle,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),

            // Job Description
            Text(
              job.jobDescription,
                style: TextStyle(
                  color: onSurfaceVariant,
                  fontSize: 14,
                ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),

            // Job Details
            Row(
              children: [
                if (job.location != null) ...[
                    Icon(Icons.location_on, size: 16, color: onSurfaceVariant),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      job.location!,
                        style: TextStyle(color: onSurfaceVariant, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),

            if (job.salaryRange != null) ...[
              Row(
                children: [
                    Icon(Icons.attach_money, size: 16, color: onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    job.salaryRange!,
                      style: TextStyle(color: onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],

            if (job.applicationDeadline != null) ...[
              Row(
                children: [
                    Icon(Icons.schedule, size: 16, color: onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(
                    'Deadline: ${DateFormat('MMM dd, yyyy').format(job.applicationDeadline!)}',
                      style: TextStyle(color: onSurfaceVariant, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],

            // Posted Date
            Text(
              'Posted ${DateFormat('MMM dd').format(job.createdAt)}',
              style: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.8), fontSize: 11),
            ),
            const Spacer(),

            // Apply Button
            SizedBox(
              width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.go('/job/${job.id}'),
                  child: const Text('View Details'),
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
} 