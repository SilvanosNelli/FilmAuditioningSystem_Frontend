import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/user_models.dart';
import '../../services/api_service.dart';

class TalentOpportunitiesScreen extends StatefulWidget {
  const TalentOpportunitiesScreen({super.key});

  @override
  State<TalentOpportunitiesScreen> createState() =>
      _TalentOpportunitiesScreenState();
}

class _TalentOpportunitiesScreenState extends State<TalentOpportunitiesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _errorMessage;
  List<Audition> _auditions = [];
  List<ApplicationItem> _applications = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Opportunities'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Applied'),
            Tab(text: 'Shortlisted'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorState()
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildAllOpportunitiesTab(),
                      _buildAppliedTab(),
                      _buildShortlistedTab(),
                    ],
                  ),
      ),
    );
  }

  Widget _buildAllOpportunitiesTab() {
    if (_auditions.isEmpty) {
      return _buildEmptyState('No active auditions');
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: _auditions.length,
        itemBuilder: (context, index) {
          return _buildAuditionCard(_auditions[index]);
        },
      ),
    );
  }

  Widget _buildAppliedTab() {
    if (_applications.isEmpty) {
      return _buildEmptyState('No applications yet');
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: _applications.length,
        itemBuilder: (context, index) {
          return _buildApplicationCard(_applications[index]);
        },
      ),
    );
  }

  Widget _buildShortlistedTab() {
    final shortlisted = _applications
        .where((app) => app.status.toUpperCase() == 'SHORTLISTED')
        .toList();

    if (shortlisted.isEmpty) {
      return _buildEmptyState('No shortlisted opportunities');
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: shortlisted.length,
        itemBuilder: (context, index) {
          return _buildApplicationCard(shortlisted[index]);
        },
      ),
    );
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _apiService.getActiveAuditions(),
        _apiService.getOwnApplications(),
      ]);

      if (!mounted) return;
      setState(() {
        _auditions = results[0] as List<Audition>;
        _applications = results[1] as List<ApplicationItem>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Widget _buildAuditionCard(Audition audition) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              audition.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onBackground,
              ),
            ),
            if (audition.role != null && audition.role!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spacing8),
                child: Text(
                  audition.role!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: AppTheme.spacing8),
            Text(
              '${audition.startDate} - ${audition.endDate}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _applyToAudition(audition.auditionId),
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicationCard(ApplicationItem application) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              application.auditionTitle ?? 'Audition',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onBackground,
              ),
            ),
            if (application.auditionRole != null &&
                application.auditionRole!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spacing8),
                child: Text(
                  application.auditionRole!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: AppTheme.spacing8),
            Text(
              application.filmmakerName ?? 'Filmmaker',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing8,
                vertical: AppTheme.spacing4,
              ),
              decoration: BoxDecoration(
                color: colors.secondary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              ),
              child: Text(
                application.status,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppTheme.spacing12),
            Text(
              'Failed to load opportunities',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppTheme.spacing8),
            Text(
              _errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyToAudition(int auditionId) async {
    try {
      await _apiService.applyToAudition(auditionId);
      if (!mounted) return;
      _showSnack('Application submitted');
      await _loadData();
    } catch (e) {
      _showSnack('Failed to apply: $e');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
