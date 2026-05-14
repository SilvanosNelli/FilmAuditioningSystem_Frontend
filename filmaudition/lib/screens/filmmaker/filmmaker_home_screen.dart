import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../config/app_theme.dart';
import 'filmmaker_talents_screen.dart';
import 'filmmaker_opportunities_screen.dart';
import 'filmmaker_interviews_screen.dart';
import 'filmmaker_profile_screen.dart';

class FilmmakerHomeScreen extends StatefulWidget {
  const FilmmakerHomeScreen({super.key});

  @override
  State<FilmmakerHomeScreen> createState() => _FilmmakerHomeScreenState();
}

class _FilmmakerHomeScreenState extends State<FilmmakerHomeScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  int? _previousIndex;
  DateTime? _lastBackPressed;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex != 0) {
          final target = _previousIndex ?? 0;
          _setIndex(target);
          return false;
        }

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
        backgroundColor: Theme.of(context).colorScheme.background,
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) => setState(() => _currentIndex = index),
          children: [
            _FilmmakerDashboardTab(onNavigate: _setIndex),
            const FilmmakerTalentsScreen(),
            const FilmmakerOpportunitiesScreen(),
            const FilmmakerInterviewsScreen(),
            const FilmmakerProfileScreen(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _setIndex,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              label: 'Talents',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.event_outlined),
              label: 'Opportunities',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              label: 'Interviews',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
          type: BottomNavigationBarType.fixed,
        ),
      ),
    );
  }

  void _setIndex(int index) {
    if (index == _currentIndex) return;
    _previousIndex = _currentIndex;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }
}

class _FilmmakerDashboardTab extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const _FilmmakerDashboardTab({required this.onNavigate});

  @override
  State<_FilmmakerDashboardTab> createState() => _FilmmakerDashboardTabState();
}

class _FilmmakerDashboardTabState extends State<_FilmmakerDashboardTab> {
  final ApiService _api = ApiService();
  bool _loading = true;
  String? _error;
  int _activeAuditions = 0;
  int _applications = 0;
  int _interviews = 0;
  int _shortlisted = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() { _loading = true; _error = null; });
    try {
      final stats = await _api.getFilmmakerDashboardStats();

      if (!mounted) return;
      setState(() {
        _activeAuditions = stats['activeAuditions'] ?? 0;
        _applications = stats['applications'] ?? 0;
        _interviews = stats['interviews'] ?? 0;
        _shortlisted = stats['shortlisted'] ?? 0;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Filmmaker Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sign Out'),
                  content: const Text('Are you sure you want to sign out?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                    TextButton(onPressed: () {
                      Navigator.pop(context);
                      context.read<AuthProvider>().logout();
                      Navigator.of(context).pushReplacementNamed('/login');
                    }, child: const Text('Sign Out')),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTheme.spacing16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: colors.onBackground,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacing8),
                        Text(
                          'Manage auditions and track talent',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacing24),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                context,
                                title: 'Active Auditions',
                                value: '$_activeAuditions',
                                icon: Icons.event_outlined,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing12),
                            Expanded(
                              child: _buildStatCard(
                                context,
                                title: 'Applications',
                                value: '$_applications',
                                icon: Icons.assignment_outlined,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacing12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                context,
                                title: 'Interviews',
                                value: '$_interviews',
                                icon: Icons.calendar_today_outlined,
                              ),
                            ),
                            const SizedBox(width: AppTheme.spacing12),
                            Expanded(
                              child: _buildStatCard(
                                context,
                                title: 'Shortlisted',
                                value: '$_shortlisted',
                                icon: Icons.star_outline,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacing24),
              const SizedBox(height: AppTheme.spacing24),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colors.onBackground,
                ),
              ),
              const SizedBox(height: AppTheme.spacing12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppTheme.spacing12,
                mainAxisSpacing: AppTheme.spacing12,
                childAspectRatio: 1.2,
                children: [
                  _buildActionCard(
                    context,
                    title: 'Talents',
                    subtitle: 'Browse talent profiles',
                    icon: Icons.people_outline,
                        onTap: () => widget.onNavigate(1),
                  ),
                  _buildActionCard(
                    context,
                    title: 'Opportunities',
                    subtitle: 'Create and manage auditions',
                    icon: Icons.event_outlined,
                    onTap: () => widget.onNavigate(2),
                  ),
                  _buildActionCard(
                    context,
                    title: 'Interviews',
                    subtitle: 'Schedule and track interviews',
                    icon: Icons.calendar_today_outlined,
                    onTap: () => widget.onNavigate(3),
                  ),
                  _buildActionCard(
                    context,
                    title: 'Profile',
                    subtitle: 'Update company details',
                    icon: Icons.person_outline,
                    onTap: () => widget.onNavigate(4),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.primary),
            const SizedBox(height: AppTheme.spacing12),
            Text(
              value,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: colors.onBackground,
              ),
            ),
            const SizedBox(height: AppTheme.spacing4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: Icon(icon, color: colors.primary),
              ),
              const SizedBox(height: AppTheme.spacing12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colors.onBackground,
                ),
              ),
              const SizedBox(height: AppTheme.spacing4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Logout handled inline in the AppBar to simplify control flow
}
