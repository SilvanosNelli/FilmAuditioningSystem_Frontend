import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../services/auth_provider.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';

class FilmmakerEditProfileScreen extends StatefulWidget {
  const FilmmakerEditProfileScreen({super.key});

  @override
  State<FilmmakerEditProfileScreen> createState() => _FilmmakerEditProfileScreenState();
}

class _FilmmakerEditProfileScreenState extends State<FilmmakerEditProfileScreen> {
  final ApiService _api = ApiService();
  bool _submitting = false;

  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  XFile? _profilePicture;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _usernameCtrl.text = user?.username ?? '';
    _emailCtrl.text = user?.email ?? '';
    final bio = user?.socials?['bio'];
    _bioCtrl.text = bio is String ? bio : '';
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProfilePicture() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _profilePicture = picked);
  }

  Future<void> _save() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      String? pictureUrl;
      if (_profilePicture != null) {
        final upload = await _api.uploadMediaAttachment(_profilePicture!, isRegistration: false);
        pictureUrl = upload.url;
      }

      final userUpdate = {
        'username': _usernameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'socials': {'bio': _bioCtrl.text.trim()},
        if (pictureUrl != null) 'profilePictureUrl': pictureUrl,
      };

      await _api.updateUserProfile(userUpdate);
      await context.read<AuthProvider>().refreshUser();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update profile: $e')));
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _pickProfilePicture,
                  child: CircleAvatar(
                    radius: 56,
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    backgroundImage: _profilePicture != null ? FileImage(File(_profilePicture!.path)) : null,
                    child: _profilePicture == null ? const Icon(Icons.camera_alt, size: 36) : null,
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacing16),
              TextField(controller: _usernameCtrl, decoration: const InputDecoration(hintText: 'Username')),
              const SizedBox(height: AppTheme.spacing12),
              TextField(controller: _emailCtrl, decoration: const InputDecoration(hintText: 'Email')),
              const SizedBox(height: AppTheme.spacing12),
              TextField(controller: _bioCtrl, maxLines: 4, decoration: const InputDecoration(hintText: 'Bio')),
              const SizedBox(height: AppTheme.spacing16),
              ElevatedButton(onPressed: _submitting ? null : _save, child: _submitting ? const CircularProgressIndicator() : const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
