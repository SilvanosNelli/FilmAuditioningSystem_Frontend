import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../config/app_theme.dart';
import 'talent_edit_profile_screen.dart';

class TalentProfileScreen extends StatefulWidget {
  const TalentProfileScreen({super.key});

  @override
  State<TalentProfileScreen> createState() => _TalentProfileScreenState();
}

class _TalentProfileScreenState extends State<TalentProfileScreen> {
  bool _isEditing = false;
  final ApiService _api = ApiService();
  bool _loading = true;
  String? _profilePictureUrl;
  Map<String, String> _socials = {};

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final profile = await _api.getTalentProfile();
      _profilePictureUrl = profile.profilePictureUrl;
      final user = context.read<AuthProvider>().user;
      if (user?.socials != null) _socials = Map<String, String>.from(user!.socials ?? {});
    } catch (_) {}
    finally {
      setState(() => _loading = false);
    }
  }

  String? _resolveProfilePictureUrl(String? url) {
    if (url == null || url.isEmpty) {
      return null;
    }

    return url.startsWith('http') ? url : '${AppConfig.baseUrl}$url';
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
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Profile Header
                  _loading
                      ? const Center(child: CircularProgressIndicator())
                      : CircleAvatar(
                          radius: 60,
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        backgroundImage: _resolveProfilePictureUrl(_profilePictureUrl) != null
                          ? NetworkImage(_resolveProfilePictureUrl(_profilePictureUrl)!)
                          : null,
                        child: _resolveProfilePictureUrl(_profilePictureUrl) == null
                              ? Icon(
                                  Icons.person_outline,
                                  size: 80,
                                  color: AppTheme.primaryColor,
                                )
                              : null,
                        ),
                  const SizedBox(height: AppTheme.spacing16),
                  Center(
                    child: Text(
                      user?.username ?? 'Talent',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  if (user?.email != null)
                    Text(
                      user!.email,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: AppTheme.spacing24),

                  // Edit Profile Button
                  if (!_isEditing)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final refreshed = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(builder: (_) => const TalentEditProfileScreen()),
                          );

                          if (refreshed == true && mounted) {
                            await _loadProfile();
                          }
                        },
                        child: const Text('Edit Profile'),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                setState(() => _isEditing = false),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () =>
                                setState(() => _isEditing = false),
                            child: const Text('Save'),
                          ),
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
                          if (user?.socials != null && user!.socials!['bio'] != null)
                            _buildProfileField('Bio', user.socials!['bio'] as String),
                          const SizedBox(height: AppTheme.spacing12),
                          if (_socials.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Socials', style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: AppTheme.spacing8),
                                ..._socials.entries.map((e) => ListTile(
                                      dense: true,
                                      title: Text(e.key),
                                      subtitle: Text(e.value),
                                      leading: const Icon(Icons.link),
                                    )),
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
