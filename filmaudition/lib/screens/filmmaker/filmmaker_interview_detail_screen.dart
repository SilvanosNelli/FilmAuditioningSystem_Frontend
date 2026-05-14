import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/user_models.dart';
import '../../services/api_service.dart';

class FilmmakerInterviewDetailScreen extends StatefulWidget {
  final int interviewId;

  const FilmmakerInterviewDetailScreen({super.key, required this.interviewId});

  @override
  State<FilmmakerInterviewDetailScreen> createState() => _FilmmakerInterviewDetailScreenState();
}

class _FilmmakerInterviewDetailScreenState extends State<FilmmakerInterviewDetailScreen> {
  final ApiService _apiService = ApiService();
  late Future<InterviewItem> _interviewFuture;
  bool _isCompleting = false;

  @override
  void initState() {
    super.initState();
    _interviewFuture = _apiService.getInterviewById(widget.interviewId);
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMMM dd, yyyy - HH:mm').format(date);
    } catch (e) {
      return dateString;
    }
  }

  Future<void> _completeInterview(InterviewItem interview, String outcome) async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);

    try {
      await _apiService.completeInterview(interview.interviewId, outcome);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(outcome == 'HIRED' ? 'Candidate selected' : 'Candidate rejected')),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to complete interview: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  Widget _buildDetailField(BuildContext context, {required IconData icon, required String label, required String value}) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: colors.onSurfaceVariant),
            const SizedBox(width: AppTheme.spacing8),
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: AppTheme.spacing8),
        Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onBackground)),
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Interview Details')),
      body: FutureBuilder<InterviewItem>(
        future: _interviewFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Failed to load interview: ${snapshot.error}'));

          final interview = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(interview.auditionTitle ?? 'Audition', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: colors.onBackground)),
                const SizedBox(height: AppTheme.spacing24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing12, vertical: AppTheme.spacing8),
                  decoration: BoxDecoration(color: _getStatusColor(interview.status).withOpacity(0.15), borderRadius: BorderRadius.circular(AppTheme.radiusSmall)),
                  child: Text(interview.status, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: _getStatusColor(interview.status), fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: AppTheme.spacing24),

                if (interview.auditionRole != null && interview.auditionRole!.isNotEmpty)
                  _buildDetailField(context, icon: Icons.theater_comedy, label: 'Role', value: interview.auditionRole!),

                if (interview.talentName != null)
                  _buildDetailField(context, icon: Icons.person, label: 'Talent', value: interview.talentName!),

                _buildDetailField(context, icon: Icons.calendar_today, label: 'Interview Date', value: _formatDate(interview.interviewDate)),

                if (interview.interviewLink != null && interview.interviewLink!.isNotEmpty)
                  _buildDetailField(context, icon: Icons.link, label: 'Interview Link', value: interview.interviewLink!),

                const SizedBox(height: AppTheme.spacing24),

                if (interview.status == 'SCHEDULED' || interview.status == 'ACCEPTED')
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton(
                        onPressed: _isCompleting ? null : () => _completeInterview(interview, 'HIRED'),
                        child: _isCompleting ? const SizedBox(height:20,width:20,child:CircularProgressIndicator(strokeWidth:2)) : const Text('Complete & Select'),
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      OutlinedButton(
                        onPressed: _isCompleting ? null : () => _completeInterview(interview, 'REJECTED'),
                        child: const Text('Complete & Reject'),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
