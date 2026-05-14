import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_theme.dart';
import '../../models/user_models.dart';
import '../../services/api_service.dart';

class InterviewDetailScreen extends StatefulWidget {
  final int interviewId;

  const InterviewDetailScreen({
    super.key,
    required this.interviewId,
  });

  @override
  State<InterviewDetailScreen> createState() => _InterviewDetailScreenState();
}

class _InterviewDetailScreenState extends State<InterviewDetailScreen> {
  final ApiService _apiService = ApiService();
  late Future<InterviewItem> _interviewFuture;
  @override
  void initState() {
    super.initState();
    _interviewFuture = _apiService.getInterviewById(widget.interviewId);
  }

  Future<void> _openLink(String link) async {
    try {
      final uri = Uri.parse(link);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open link: $link')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open link: ${e.toString()}')),
        );
      }
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMMM dd, yyyy - HH:mm').format(date);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interview Details'),
      ),
      body: FutureBuilder<InterviewItem>(
        future: _interviewFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: colors.error,
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'Failed to load interview',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          }

          final interview = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Audition Title
                Text(
                  interview.auditionTitle ?? 'Audition',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colors.onBackground,
                  ),
                ),
                const SizedBox(height: AppTheme.spacing24),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacing12,
                    vertical: AppTheme.spacing8,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(interview.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  ),
                  child: Text(
                    interview.status,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _getStatusColor(interview.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacing24),

                // Role
                if (interview.auditionRole != null && interview.auditionRole!.isNotEmpty)
                  _buildDetailField(
                    context,
                    icon: Icons.theater_comedy,
                    label: 'Role',
                    value: interview.auditionRole!,
                  ),

                // Filmmaker
                if (interview.filmmakerName != null)
                  _buildDetailField(
                    context,
                    icon: Icons.person,
                    label: 'Filmmaker',
                    value: interview.filmmakerName!,
                  ),

                // Interview Date
                _buildDetailField(
                  context,
                  icon: Icons.calendar_today,
                  label: 'Interview Date',
                  value: _formatDate(interview.interviewDate),
                ),

                // Interview Link
                if (interview.interviewLink != null && interview.interviewLink!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailField(
                        context,
                        icon: Icons.link,
                        label: 'Interview Link',
                        value: interview.interviewLink!,
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _openLink(interview.interviewLink!),
                          icon: const Icon(Icons.open_in_browser),
                          label: const Text('Open Link'),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: AppTheme.spacing32),

                // Filmmaker will complete interviews; talent cannot accept here.
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailField(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: AppTheme.spacing8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacing8),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.onBackground,
          ),
        ),
        const SizedBox(height: AppTheme.spacing24),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'SCHEDULED':
        return Colors.blue;
      case 'ACCEPTED':
        return Colors.green;
      case 'COMPLETED':
        return Colors.purple;
      case 'CANCELLED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
