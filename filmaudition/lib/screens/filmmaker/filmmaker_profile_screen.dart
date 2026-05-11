import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../config/app_theme.dart';

class FilmmakerProfileScreen extends StatefulWidget {
  const FilmmakerProfileScreen({super.key});

  @override
  State<FilmmakerProfileScreen> createState() => _FilmmakerProfileScreenState();
}

class _FilmmakerProfileScreenState extends State<FilmmakerProfileScreen> {
  bool _isEditing = false;
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _bioController;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _emailController = TextEditingController();
    _bioController = TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final user = authProvider.user;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacing16,
                AppTheme.spacing8,
                AppTheme.spacing16,
                AppTheme.spacing16,
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Header
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    child: Icon(
                      Icons.business_outlined,
                      size: 80,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                    Center(
                      child: Text(
                        user?.username ?? 'Filmmaker',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  const SizedBox(height: AppTheme.spacing8),
                  if (user?.email != null)
                      Center(
                        child: Text(
                          user!.email,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color:
                                    Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  const SizedBox(height: AppTheme.spacing24),

                  // Edit Profile Button
                  if (!_isEditing)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _usernameController.text = user?.username ?? '';
                          _emailController.text = user?.email ?? '';
                          final bio = user?.socials?['bio'];
                          _bioController.text = bio is String ? bio : '';
                          setState(() => _isEditing = true);
                        },
                        child: const Text('Edit Profile'),
                      ),
                    )
                  else
                    Column(
                      children: [
                        TextField(
                          controller: _usernameController,
                          decoration: const InputDecoration(labelText: 'Username'),
                        ),
                        const SizedBox(height: AppTheme.spacing12),
                        TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                        const SizedBox(height: AppTheme.spacing12),
                        TextField(
                          controller: _bioController,
                          maxLines: 3,
                          decoration: const InputDecoration(labelText: 'Bio'),
                        ),
                        const SizedBox(height: AppTheme.spacing12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => setState(() => _isEditing = false),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final data = {
                                    'username': _usernameController.text.trim(),
                                    'email': _emailController.text.trim(),
                                    'socials': {'bio': _bioController.text.trim()},
                                  };
                                  try {
                                    await _apiService.updateUserProfile(data);
                                    // Refresh provider
                                    await context.read<AuthProvider>().refreshUser();
                                    setState(() => _isEditing = false);
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Profile updated')),
                                    );
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Failed to update profile: $e')),
                                    );
                                  }
                                },
                                child: const Text('Save'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  const SizedBox(height: AppTheme.spacing24),

                  // Profile Information
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacing16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profile Information',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppTheme.spacing16),
                          _buildProfileField('Email', user?.email ?? 'N/A'),
                          const SizedBox(height: AppTheme.spacing12),
                          _buildProfileField(
                            'Username',
                            user?.username ?? 'N/A',
                          ),
                          const SizedBox(height: AppTheme.spacing12),
                          // Status removed from public profile display
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing16),

                  // Application Status Notice
                  Card(
                    color: AppTheme.warningColor.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacing16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppTheme.warningColor,
                              ),
                              const SizedBox(width: AppTheme.spacing12),
                              Expanded(
                                child: Text(
                                  'Your application is pending admin approval. You will have full access once approved.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppTheme.warningColor,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing16),

                  // Settings
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacing16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Settings',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppTheme.spacing16),
                          ListTile(
                            title: const Text('Notifications'),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {},
                          ),
                          ListTile(
                            title: const Text('Privacy'),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: AppTheme.spacing8),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
