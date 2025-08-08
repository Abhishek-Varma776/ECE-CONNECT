import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/user_provider.dart';
import '../../services/database_service.dart';
import '../../models/job_model.dart';
import '../../models/user_model.dart';
import '../../utils/constants.dart';
import 'package:intl/intl.dart';

class PostJobScreen extends ConsumerStatefulWidget {
  const PostJobScreen({super.key});

  @override
  ConsumerState<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends ConsumerState<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jobTitleController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _jobDescriptionController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _locationController = TextEditingController();
  final _salaryRangeController = TextEditingController();
  
  DateTime? _applicationDeadline;
  bool _isLoading = false;

  @override
  void dispose() {
    _jobTitleController.dispose();
    _companyNameController.dispose();
    _jobDescriptionController.dispose();
    _requirementsController.dispose();
    _locationController.dispose();
    _salaryRangeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _applicationDeadline) {
      setState(() {
        _applicationDeadline = picked;
      });
    }
  }

  Future<void> _postJob() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final currentUser = ref.read(userNotifierProvider).currentUser;
      if (currentUser == null) return;

      final job = Job(
        id: '', // Will be set by database
        postedBy: currentUser.id,
        companyName: _companyNameController.text.trim(),
        jobTitle: _jobTitleController.text.trim(),
        jobDescription: _jobDescriptionController.text.trim(),
        requirements: _requirementsController.text.trim().isEmpty 
            ? null 
            : _requirementsController.text.trim(),
        location: _locationController.text.trim().isEmpty 
            ? null 
            : _locationController.text.trim(),
        salaryRange: _salaryRangeController.text.trim().isEmpty 
            ? null 
            : _salaryRangeController.text.trim(),
        applicationDeadline: _applicationDeadline,
        isActive: true,
        createdAt: DateTime.now(),
      );

      final databaseService = DatabaseService();
      await databaseService.createJob(job);

      if (mounted) {
        context.go('/');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job posted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error posting job: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(userNotifierProvider).currentUser;

    if (currentUser?.userType != UserType.alumni) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Post Job'),
        ),
        body: const Center(
          child: Text('Only alumni can post jobs.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Job Opportunity'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Text(
                  'Share Job Opportunity',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Help current students find great opportunities',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 32),

                // Job Title
                TextFormField(
                  controller: _jobTitleController,
                  decoration: const InputDecoration(
                    labelText: 'Job Title *',
                    prefixIcon: Icon(Icons.work),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter job title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Company Name
                TextFormField(
                  controller: _companyNameController,
                  decoration: const InputDecoration(
                    labelText: 'Company Name *',
                    prefixIcon: Icon(Icons.business),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter company name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Job Description
                TextFormField(
                  controller: _jobDescriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Job Description *',
                    prefixIcon: Icon(Icons.description),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter job description';
                    }
                    if (value.length < 50) {
                      return 'Description should be at least 50 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Requirements
                TextFormField(
                  controller: _requirementsController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Requirements (Optional)',
                    prefixIcon: Icon(Icons.checklist),
                    border: OutlineInputBorder(),
                    helperText: 'List the skills and qualifications needed',
                  ),
                ),
                const SizedBox(height: 16),

                // Location
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location (Optional)',
                    prefixIcon: Icon(Icons.location_on),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // Salary Range
                TextFormField(
                  controller: _salaryRangeController,
                  decoration: const InputDecoration(
                    labelText: 'Salary Range (Optional)',
                    prefixIcon: Icon(Icons.attach_money),
                    border: OutlineInputBorder(),
                    helperText: r'e.g., $50,000 - $70,000 per year',
                  ),
                ),
                const SizedBox(height: 16),

                // Application Deadline
                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Application Deadline (Optional)',
                      prefixIcon: Icon(Icons.schedule),
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _applicationDeadline == null
                              ? 'Select date'
                              : DateFormat('MMM dd, yyyy').format(_applicationDeadline!),
                          style: TextStyle(
                            color: _applicationDeadline == null 
                                ? Colors.grey[600] 
                                : Colors.black,
                          ),
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Post Job Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _postJob,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Post Job',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                ),
                const SizedBox(height: 16),

                // Cancel Button
                OutlinedButton(
                  onPressed: _isLoading ? null : () => context.go('/'),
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
} 