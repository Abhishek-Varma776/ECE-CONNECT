import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/user_provider.dart';
import '../../services/storage_service.dart';
import '../../utils/constants.dart';
import '../../models/user_model.dart';
import 'dart:io';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentCompanyController = TextEditingController();
  final _positionController = TextEditingController();
  final _cgpaController = TextEditingController();
  
  File? _selectedImage;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentCompanyController.dispose();
    _positionController.dispose();
    _cgpaController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final storageService = StorageService();
    final image = await storageService.pickImageFromGallery();
    
    if (image != null) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  Future<void> _completeProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final currentUser = ref.read(userNotifierProvider).currentUser;
      if (currentUser == null) return;

      final storageService = StorageService();
      String? photoUrl;

      // Upload profile photo if selected
      if (_selectedImage != null) {
        photoUrl = await storageService.uploadProfilePhoto(_selectedImage!, currentUser.id);
      }

      // Prepare updates
      final updates = <String, dynamic>{
        'is_profile_complete': true,
      };

      if (currentUser.userType == UserType.alumni) {
        if (_currentCompanyController.text.isNotEmpty) {
          updates['current_company'] = _currentCompanyController.text.trim();
        }
        if (_positionController.text.isNotEmpty) {
          updates['position'] = _positionController.text.trim();
        }
      } else {
        if (_cgpaController.text.isNotEmpty) {
          updates['cgpa'] = double.tryParse(_cgpaController.text);
        }
      }

      if (photoUrl != null) {
        updates['profile_photo_url'] = photoUrl;
      }

      // Update profile
      await ref.read(userNotifierProvider.notifier).updateProfile(
        userId: currentUser.id,
        updates: updates,
      );

      if (mounted) {
        context.go('/');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile completed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error completing profile: $e'),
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

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Welcome Message
                Text(
                  'Welcome to VGNTECECONNECT!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Let\'s complete your profile to get started',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 32),

                // Profile Photo Section
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickImage,
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: AppColors.primary,
                          child: _selectedImage != null
                              ? ClipOval(
                                  child: Image.file(
                                    _selectedImage!,
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : currentUser.profilePhotoUrl != null
                                  ? ClipOval(
                                      child: Image.network(
                                        currentUser.profilePhotoUrl!,
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                            size: 60,
                                          );
                                        },
                                      ),
                                    )
                                  : const Icon(
                                      Icons.person,
                                      color: Colors.white,
                                      size: 60,
                                    ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _pickImage,
                        child: const Text('Add Profile Photo'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // User Info Display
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
                        _buildInfoRow('Name', currentUser.fullName),
                        _buildInfoRow('College ID', currentUser.collegeId),
                        _buildInfoRow('Email', currentUser.email),
                        _buildInfoRow('Branch', currentUser.branch),
                        _buildInfoRow('Type', currentUser.userType == UserType.alumni ? 'Alumni' : 'Student'),
                        if (currentUser.userType == UserType.student && currentUser.yearOfStudy != null)
                          _buildInfoRow('Year of Study', 'Year ${currentUser.yearOfStudy}'),
                        if (currentUser.userType == UserType.alumni && currentUser.yearOfGraduation != null)
                          _buildInfoRow('Graduation Year', currentUser.yearOfGraduation.toString()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Additional Information
                Text(
                  'Additional Information',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Conditional fields based on user type
                if (currentUser.userType == UserType.alumni) ...[
                  // Alumni fields
                  TextFormField(
                    controller: _currentCompanyController,
                    decoration: const InputDecoration(
                      labelText: 'Current Company (Optional)',
                      prefixIcon: Icon(Icons.business),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _positionController,
                    decoration: const InputDecoration(
                      labelText: 'Position (Optional)',
                      prefixIcon: Icon(Icons.work),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ] else ...[
                  // Student fields
                  TextFormField(
                    controller: _cgpaController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'CGPA (Optional)',
                      prefixIcon: Icon(Icons.grade),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final cgpa = double.tryParse(value);
                        if (cgpa == null || cgpa < 0 || cgpa > 10) {
                          return 'Please enter a valid CGPA between 0 and 10';
                        }
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 32),

                // Complete Profile Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _completeProfile,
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
                          'Complete Profile',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                ),
                const SizedBox(height: 16),

                // Skip for now
                TextButton(
                  onPressed: _isLoading ? null : () => context.go('/'),
                  child: const Text('Skip for now'),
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