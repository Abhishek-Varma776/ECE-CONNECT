import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/user_provider.dart';
import '../../services/database_service.dart';
import '../../services/storage_service.dart';
import '../../models/job_model.dart';
import '../../models/user_model.dart';
import '../../utils/constants.dart';
import 'dart:io';

class ApplyJobScreen extends ConsumerStatefulWidget {
  final String jobId;

  const ApplyJobScreen({super.key, required this.jobId});

  @override
  ConsumerState<ApplyJobScreen> createState() => _ApplyJobScreenState();
}

class _ApplyJobScreenState extends ConsumerState<ApplyJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _coverLetterController = TextEditingController();
  
  Job? _job;
  File? _selectedResume;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadJobDetails();
  }

  @override
  void dispose() {
    _coverLetterController.dispose();
    super.dispose();
  }

  Future<void> _loadJobDetails() async {
    try {
      final databaseService = DatabaseService();
      final job = await databaseService.getJob(widget.jobId);
      
      setState(() {
        _job = job;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading job details: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickResume() async {
    final storageService = StorageService();
    final file = await storageService.pickPDFFile();
    
    if (file != null) {
      setState(() {
        _selectedResume = file;
      });
    }
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final currentUser = ref.read(userNotifierProvider).currentUser;
      if (currentUser == null) return;

      final storageService = StorageService();
      String? resumeUrl;

      // Upload resume if selected
      if (_selectedResume != null) {
        resumeUrl = await storageService.uploadResume(_selectedResume!, currentUser.id);
      }

      // Submit application
      final databaseService = DatabaseService();
      await databaseService.createJobApplication(
        jobId: widget.jobId,
        applicantId: currentUser.id,
        resumeUrl: resumeUrl,
        coverLetter: _coverLetterController.text.trim().isEmpty 
            ? null 
            : _coverLetterController.text.trim(),
      );

      if (mounted) {
        context.go('/');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Application submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting application: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_job == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Apply for Job'),
        ),
        body: const Center(
          child: Text('Job not found'),
        ),
      );
    }

    final currentUser = ref.watch(userNotifierProvider).currentUser;

    if (currentUser?.userType != UserType.student) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Apply for Job'),
        ),
        body: const Center(
          child: Text('Only students can apply for jobs.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Apply for Job'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Job Info Header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _job!.jobTitle,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _job!.companyName,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                        if (_job!.location != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text(
                                _job!.location!,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Application Form
                Text(
                  'Application Details',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Applicant Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Information',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow('Name', currentUser!.fullName),
                        _buildInfoRow('College ID', currentUser.collegeId),
                        _buildInfoRow('Branch', currentUser.branch),
                        if (currentUser.yearOfStudy != null)
                          _buildInfoRow('Year of Study', 'Year ${currentUser.yearOfStudy}'),
                        if (currentUser.cgpa != null)
                          _buildInfoRow('CGPA', currentUser.cgpa!.toString()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Resume Upload
                Text(
                  'Resume',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.description, color: AppColors.primary),
                            const SizedBox(width: 8),
                            const Text(
                              'Upload Resume (PDF)',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_selectedResume != null) ...[
                          Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedResume!.path.split('/').last,
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedResume = null;
                                  });
                                },
                                icon: const Icon(Icons.close),
                                iconSize: 20,
                              ),
                            ],
                          ),
                        ] else ...[
                          OutlinedButton.icon(
                            onPressed: _pickResume,
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Select PDF File'),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          'Upload your resume in PDF format. This will be shared with the employer.',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Cover Letter
                Text(
                  'Cover Letter (Optional)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _coverLetterController,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Write a cover letter explaining why you\'re interested in this position',
                    border: OutlineInputBorder(),
                    helperText: 'This is optional but highly recommended',
                  ),
                ),
                const SizedBox(height: 32),

                // Submit Button
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitApplication,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Submit Application',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                ),
                const SizedBox(height: 16),

                // Cancel Button
                OutlinedButton(
                  onPressed: _isSubmitting ? null : () => context.go('/job/${widget.jobId}'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 