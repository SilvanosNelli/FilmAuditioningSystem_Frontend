import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/user_models.dart';
import '../../services/api_service.dart';
import 'interview_detail_screen.dart';

class TalentInterviewsScreen extends StatefulWidget {
  const TalentInterviewsScreen({super.key});

  @override
  State<TalentInterviewsScreen> createState() => _TalentInterviewsScreenState();
}

class _TalentInterviewsScreenState extends State<TalentInterviewsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _errorMessage;
  List<InterviewItem> _interviews = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadInterviews();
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
        title: const Text('Interviews'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Completed'),
            Tab(text: 'Selected'),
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
                      _buildUpcomingTab(),
                      _buildCompletedTab(),
                      _buildSelectedTab(),
                    ],
                  ),
      ),
    );
  }

  Widget _buildUpcomingTab() {
    final upcoming = _interviews.where(_isUpcoming).toList();
    if (upcoming.isEmpty) {
      return _buildEmptyState('No upcoming interviews');
    }

    return RefreshIndicator(
      onRefresh: _loadInterviews,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: upcoming.length,
        itemBuilder: (context, index) {
          return _buildInterviewCard(upcoming[index]);
        },
      ),
    );
  }

  Widget _buildCompletedTab() {
    final completed = _interviews
        .where((item) => item.status.toUpperCase() == 'COMPLETED')
        .toList();

    if (completed.isEmpty) {
      return _buildEmptyState('No completed interviews');
    }

    return RefreshIndicator(
      onRefresh: _loadInterviews,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: completed.length,
        itemBuilder: (context, index) {
          return _buildInterviewCard(completed[index]);
        },
      ),
    );
  }

  Widget _buildSelectedTab() {
    final selected = _interviews
        .where((item) => item.status.toUpperCase() == 'ACCEPTED')
        .toList();

    if (selected.isEmpty) {
      return _buildEmptyState('No selected interviews');
    }

    return RefreshIndicator(
      onRefresh: _loadInterviews,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: selected.length,
        itemBuilder: (context, index) {
          return _buildInterviewCard(selected[index]);
        },
      ),
    );
  }

  Future<void> _loadInterviews() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final interviews = await _apiService.getOwnInterviews();
      if (!mounted) return;
      setState(() {
        _interviews = interviews;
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

  bool _isUpcoming(InterviewItem item) {
    final status = item.status.toUpperCase();
    if (status == 'CANCELLED' || status == 'COMPLETED') return false;
    return true;
  }

  Widget _buildInterviewCard(InterviewItem item) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => InterviewDetailScreen(interviewId: item.interviewId),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.auditionTitle ?? 'Interview',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colors.onBackground,
                ),
              ),
              if (item.auditionRole != null && item.auditionRole!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppTheme.spacing8),
                  child: Text(
                    item.auditionRole!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(height: AppTheme.spacing8),
              Text(
                item.interviewDate,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                ),
              ),
              if (item.filmmakerName != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppTheme.spacing8),
                  child: Text(
                    item.filmmakerName!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                    ),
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
                  item.status,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.secondary,
                  ),
                ),
              ),
            ],
          ),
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
              'Failed to load interviews',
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
              onPressed: _loadInterviews,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
