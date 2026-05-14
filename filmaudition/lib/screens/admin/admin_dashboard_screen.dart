import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../config/app_theme.dart';
import 'admin_pending_filmmakers_screen.dart';
import 'admin_create_admin_screen.dart';
import 'admin_user_management_screen.dart';
import 'admin_notifications_screen.dart';
import 'admin_server_health_screen.dart';
import 'admin_logs_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  DateTime? _lastBackPressed;
  final ApiService _apiService = ApiService();
  bool _isLoadingStats = false;
  String? _statsError;
  int _pendingFilmmakersCount = 0;
  int _usersCount = 0;
  int _notificationsCount = 0;

  String _adminGreetingName() {
    final user = context.read<AuthProvider>().user;
    final socialName = user?.socials?['firstName']?.toString().trim();
    final socialFullName = user?.socials?['name']?.toString().trim();
    final username = user?.username.trim();

    String preferred = 'Admin';
    if (socialName != null && socialName.isNotEmpty) {
      preferred = socialName;
    } else if (socialFullName != null && socialFullName.isNotEmpty) {
      preferred = socialFullName;
    } else if (username != null && username.isNotEmpty) {
      preferred = username;
    }

    final tokens = preferred.split(RegExp(r'[\s._-]+'));
    final firstToken = tokens.isNotEmpty ? tokens.first.trim() : preferred;
    return firstToken.isNotEmpty ? firstToken : 'Admin';
  }

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoadingStats = true;
      _statsError = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        _apiService.getPendingFilmmakers(),
        _apiService.getAdminUsers(),
        _apiService.getAdminNotifications(),
      ]);

      if (!mounted) return;
      setState(() {
        _pendingFilmmakersCount = (results[0] as List).length;
        _usersCount = (results[1] as List).length;
        _notificationsCount = (results[2] as List).length;
        _isLoadingStats = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statsError = e.toString();
        _isLoadingStats = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final now = DateTime.now();
        if (_lastBackPressed == null || now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
          _lastBackPressed = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Press back again to exit')),
          );
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _handleLogout,
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Message
                Text(
                  'Welcome, ${_adminGreetingName()}',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: AppTheme.spacing4),
                Text(
                  'Manage and monitor the platform',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppTheme.spacing12),

                if (_isLoadingStats)
                  const Padding(
                    padding: EdgeInsets.only(bottom: AppTheme.spacing16),
                    child: LinearProgressIndicator(),
                  ),
                if (_statsError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.spacing16),
                    child: Text(
                      _statsError!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),

                // Recent Activity Card
                _buildDashboardCard(
                  title: 'Recent Activity',
                  subtitle: 'Latest notifications and actions',
                  icon: Icons.history,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AdminLogsScreen(
                          apiService: _apiService,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacing8),

                // Pending Approvals Card
                _buildDashboardCard(
                  title: 'Pending Approvals',
                  subtitle: 'Filmmaker applications waiting review',
                  icon: Icons.pending_actions,
                  badgeCount: _pendingFilmmakersCount,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (_) => AdminPendingFilmmakersScreen(
                              apiService: _apiService,
                              onUpdated: _loadStats,
                            ),
                          ),
                        )
                        .then((_) => _loadStats());
                  },
                ),
                const SizedBox(height: AppTheme.spacing8),

                // Server Health Card
                _buildDashboardCard(
                  title: 'Server Health',
                  subtitle: 'CPU, RAM, and uptime status',
                  icon: Icons.storage,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AdminServerHealthScreen(
                          apiService: _apiService,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacing12),

                // Management Options
                Text(
                  'Management',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppTheme.spacing8),

                // User Management
                _buildManagementOption(
                  icon: Icons.people_outline,
                  title: 'User Management',
                  subtitle: 'Manage talents, filmmakers, and admins ($_usersCount)',
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (_) => AdminUserManagementScreen(
                              apiService: _apiService,
                              onUpdated: _loadStats,
                            ),
                          ),
                        )
                        .then((_) => _loadStats());
                  },
                ),
                const SizedBox(height: AppTheme.spacing4),

                // Create Admin Users
                _buildManagementOption(
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'Create Admin User',
                  subtitle: 'Grant admin access to another platform user',
                  onTap: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder: (_) => AdminCreateAdminScreen(
                              apiService: _apiService,
                              onCreated: _loadStats,
                            ),
                          ),
                        )
                        .then((_) => _loadStats());
                  },
                ),
                const SizedBox(height: AppTheme.spacing4),

                // Notification System
                _buildManagementOption(
                  icon: Icons.notifications_outlined,
                  title: 'Notification System',
                  subtitle: 'View all notifications ($_notificationsCount)',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AdminNotificationsScreen(
                          apiService: _apiService,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacing4),

                // Refresh Dashboard
                _buildManagementOption(
                  icon: Icons.refresh,
                  title: 'Refresh Dashboard',
                  subtitle: 'Reload dashboard metrics',
                  onTap: _loadStats,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required String subtitle,
    required IconData icon,
    int? badgeCount,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing12),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.primaryColor,
                  size: 32,
                ),
              ),
              const SizedBox(width: AppTheme.spacing16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppTheme.spacing4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (badgeCount != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  ),
                  child: Text(
                    badgeCount.toString(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                    ),
                  ),
                ),
              const Icon(Icons.arrow_forward_ios),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManagementOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryColor),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
              Navigator.of(context).pushReplacementNamed('/login');
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
