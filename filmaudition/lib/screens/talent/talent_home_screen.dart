import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../config/app_theme.dart';
import 'talent_portfolio_screen.dart';
import 'talent_opportunities_screen.dart';
import 'talent_interviews_screen.dart';
import 'talent_profile_screen.dart';

class TalentHomeScreen extends StatefulWidget {
  const TalentHomeScreen({super.key});

  @override
  State<TalentHomeScreen> createState() => _TalentHomeScreenState();
}

class _TalentHomeScreenState extends State<TalentHomeScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  int? _previousIndex;
  DateTime? _lastBackPressed;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // If not on dashboard, go back to previous tab (or dashboard)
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
            _TalentDashboardTab(onNavigate: _setIndex),
            const TalentPortfolioScreen(),
            const TalentOpportunitiesScreen(),
            const TalentInterviewsScreen(),
            const TalentProfileScreen(),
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
              icon: Icon(Icons.photo_library_outlined),
              label: 'Portfolio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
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

class _TalentDashboardTab extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const _TalentDashboardTab({required this.onNavigate});

  @override
  State<_TalentDashboardTab> createState() => _TalentDashboardTabState();
}

class _TalentDashboardTabState extends State<_TalentDashboardTab> {
  final ApiService _api = ApiService();
  int _portfolioCount = 0;
  int _activeApplications = 0;
  int _interviews = 0;
  int _shortlisted = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final portfolioItems = await _api.getOwnPortfolio();
      final applications = await _api.getOwnApplications();
      final interviews = await _api.getOwnInterviews();

      if (!mounted) return;

      int activeAppCount = 0;
      int shortlistedCount = 0;

      for (final app in applications) {
        if (app.status == 'APPLIED') {
          activeAppCount++;
        } else if (app.status == 'SHORTLISTED') {
          shortlistedCount++;
        }
      }

      setState(() {
        _portfolioCount = portfolioItems.length;
        _activeApplications = activeAppCount;
        _interviews = interviews.length;
        _shortlisted = shortlistedCount;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Talent Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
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
                'Manage your portfolio and auditions',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppTheme.spacing24),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_error != null)
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacing12),
                  decoration: BoxDecoration(
                    color: colors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: colors.error),
                      const SizedBox(width: AppTheme.spacing12),
                      Expanded(
                        child: Text(
                          'Failed to load stats',
                          style: TextStyle(color: colors.error),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            title: 'Portfolio Items',
                            value: '$_portfolioCount',
                            icon: Icons.photo_library_outlined,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacing12),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            title: 'Active Applications',
                            value: '$_activeApplications',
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
                  ],
                ),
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
                    title: 'Portfolio',
                    subtitle: 'Upload and manage work',
                    icon: Icons.photo_library_outlined,
                    onTap: () => widget.onNavigate(1),
                  ),
                  _buildActionCard(
                    context,
                    title: 'Opportunities',
                    subtitle: 'Browse open auditions',
                    icon: Icons.search,
                    onTap: () => widget.onNavigate(2),
                  ),
                  _buildActionCard(
                    context,
                    title: 'Interviews',
                    subtitle: 'View interview schedule',
                    icon: Icons.calendar_today_outlined,
                    onTap: () => widget.onNavigate(3),
                  ),
                  _buildActionCard(
                    context,
                    title: 'Profile',
                    subtitle: 'Edit personal details',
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

  void _handleLogout(BuildContext context) {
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
