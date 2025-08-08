import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  final sb.SupabaseClient _supabase = sb.Supabase.instance.client;
  final ImagePicker _imagePicker = ImagePicker();

  // Upload profile photo
  Future<String?> uploadProfilePhoto(File imageFile, String userId) async {
    try {
      final fileName = 'profile_$userId.jpg';
      final filePath = 'profile_photos/$fileName';
      
      await _supabase.storage
          .from('avatars')
          .upload(filePath, imageFile);
      
      final publicUrl = _supabase.storage
          .from('avatars')
          .getPublicUrl(filePath);
      
      return publicUrl;
    } catch (e) {
      debugPrint('Error uploading profile photo: $e');
      return null;
    }
  }

  // Upload resume
  Future<String?> uploadResume(File file, String userId) async {
    try {
      final fileName = 'resume_$userId.pdf';
      final filePath = 'resumes/$fileName';
      
      await _supabase.storage
          .from('documents')
          .upload(filePath, file);
      
      final publicUrl = _supabase.storage
          .from('documents')
          .getPublicUrl(filePath);
      
      return publicUrl;
    } catch (e) {
      debugPrint('Error uploading resume: $e');
      return null;
    }
  }

  // Upload achievement document
  Future<String?> uploadAchievementDocument(File file, String achievementId) async {
    try {
      final fileName = 'achievement_$achievementId.pdf';
      final filePath = 'achievements/$fileName';
      
      await _supabase.storage
          .from('documents')
          .upload(filePath, file);
      
      final publicUrl = _supabase.storage
          .from('documents')
          .getPublicUrl(filePath);
      
      return publicUrl;
    } catch (e) {
      debugPrint('Error uploading achievement document: $e');
      return null;
    }
  }

  // Pick image from gallery
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image: $e');
      return null;
    }
  }

  // Pick image from camera
  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error taking photo: $e');
      return null;
    }
  }

  // Pick PDF file
  Future<File?> pickPDFFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      
      if (result != null) {
        return File(result.files.single.path!);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking PDF file: $e');
      return null;
    }
  }

  // Delete file
  Future<void> deleteFile(String bucket, String filePath) async {
    try {
      await _supabase.storage
          .from(bucket)
          .remove([filePath]);
    } catch (e) {
      debugPrint('Error deleting file: $e');
    }
  }

  // Get file URL
  String getFileUrl(String bucket, String filePath) {
    return _supabase.storage
        .from(bucket)
        .getPublicUrl(filePath);
  }

  // Download file
  Future<Uint8List?> downloadFile(String bucket, String filePath) async {
    try {
      final response = await _supabase.storage
          .from(bucket)
          .download(filePath);
      
      return response;
    } catch (e) {
      debugPrint('Error downloading file: $e');
      return null;
    }
  }
}