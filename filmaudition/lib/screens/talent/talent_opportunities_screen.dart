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
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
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
    final filtered = _searchQuery.trim().isEmpty
        ? _auditions
        : _auditions
            .where((a) => a.title.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    if (filtered.isEmpty) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search auditions by title',
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          Expanded(child: _buildEmptyState('No active auditions')),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search auditions by title',
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                return _buildAuditionCard(filtered[index]);
              },
            ),
          ),
        ],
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
    final status = _auditionStatus(audition);
    final alreadyApplied = _applications.any((app) => app.auditionId == audition.auditionId);
    final disabled = alreadyApplied || status != 'Active';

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
            const SizedBox(height: AppTheme.spacing8),
            _statusChip(status),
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
              child: Builder(builder: (context) {
                return ElevatedButton(
                  onPressed: disabled ? null : () => _applyToAudition(audition.auditionId),
                  style: disabled ? ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.12)) : null,
                  child: Text(alreadyApplied ? 'Applied' : status == 'Applications Closed' ? 'Closed' : status == 'Ended' ? 'Ended' : 'Apply'),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    final colors = Theme.of(context).colorScheme;
    final background = status == 'Ended'
        ? colors.error.withOpacity(0.12)
        : status == 'Applications Closed'
            ? colors.tertiary.withOpacity(0.14)
            : colors.primary.withOpacity(0.12);
    final foreground = status == 'Ended'
        ? colors.error
        : status == 'Applications Closed'
            ? colors.tertiary
            : colors.primary;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing8, vertical: AppTheme.spacing4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        ),
        child: Text(status, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: foreground)),
      ),
    );
  }

  Widget _buildApplicationCard(ApplicationItem application) {
    final colors = Theme.of(context).colorScheme;
    final canWithdraw = !['REJECTED', 'WITHDRAWN', 'HIRED'].contains(application.status);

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
            if (canWithdraw)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spacing16),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _handleWithdraw(application),
                    child: const Text('Withdraw'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleWithdraw(ApplicationItem application) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Withdraw Application'),
        content: Text('Are you sure you want to withdraw from "${application.auditionTitle}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _apiService.withdrawApplication(application.applicationId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application withdrawn')),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to withdraw: ${e.toString()}')),
        );
      }
    }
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

  String _auditionStatus(Audition audition) {
    final end = DateTime.tryParse(audition.endDate);
    if (end != null && end.isBefore(DateTime.now())) {
      return 'Ended';
    }
    if (audition.applicationsClosed) {
      return 'Applications Closed';
    }
    return 'Active';
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
