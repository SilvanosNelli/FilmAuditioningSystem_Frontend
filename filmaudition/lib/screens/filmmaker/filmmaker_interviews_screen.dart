import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/user_models.dart';
import '../../services/api_service.dart';
import 'filmmaker_interview_detail_screen.dart';
import 'package:intl/intl.dart';

class FilmmakerInterviewsScreen extends StatefulWidget {
  const FilmmakerInterviewsScreen({super.key});

  @override
  State<FilmmakerInterviewsScreen> createState() =>
      _FilmmakerInterviewsScreenState();
}

class _FilmmakerInterviewsScreenState extends State<FilmmakerInterviewsScreen>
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
            Tab(text: 'Scheduled'),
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
                ? Center(child: Text(_errorMessage!))
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildScheduledTab(),
                      _buildCompletedTab(),
                      _buildSelectedTab(),
                    ],
                  ),
      ),
    );
  }

  Widget _buildScheduledTab() {
    final scheduled = _interviews.where((i) => _isScheduled(i)).toList();
    if (scheduled.isEmpty) return _buildEmptyState('No scheduled interviews');

    return RefreshIndicator(
      onRefresh: _loadInterviews,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: scheduled.length,
        itemBuilder: (context, index) => GestureDetector(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FilmmakerInterviewDetailScreen(interviewId: scheduled[index].interviewId))).then((v) {
            if (v == true) _loadInterviews();
          }),
          child: _buildInterviewCard(scheduled[index]),
        ),
      ),
    );
  }

  Widget _buildCompletedTab() {
    final completed = _interviews
        .where((item) => item.status.toUpperCase() == 'COMPLETED')
        .toList();

    if (completed.isEmpty) return _buildEmptyState('No completed interviews');

    return RefreshIndicator(
      onRefresh: _loadInterviews,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: completed.length,
        itemBuilder: (context, index) => _buildInterviewCard(completed[index]),
      ),
    );
  }

  Widget _buildSelectedTab() {
    final selected = _interviews
        .where((item) => item.applicationStatus?.toUpperCase() == 'HIRED')
        .toList();

    if (selected.isEmpty) return _buildEmptyState('No selected talents yet');

    return RefreshIndicator(
      onRefresh: _loadInterviews,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: selected.length,
        itemBuilder: (context, index) => _buildInterviewCard(selected[index]),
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

  bool _isScheduled(InterviewItem item) {
    final status = item.status.toUpperCase();
    if (status == 'CANCELLED' || status == 'COMPLETED') return false;
    return true;
  }

  Widget _buildInterviewCard(InterviewItem item) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.auditionTitle ?? 'Interview'} ${item.talentName != null ? '- ${item.talentName}' : ''}',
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
              _formatDate(item.interviewDate),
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
                item.status,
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

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMMM dd, yyyy - HH:mm').format(date);
    } catch (e) {
      return dateString;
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
}
