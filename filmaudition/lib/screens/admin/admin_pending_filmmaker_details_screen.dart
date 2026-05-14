import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_config.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class AdminPendingFilmmakerDetailsScreen extends StatefulWidget {
  final ApiService apiService;
  final int userId;

  const AdminPendingFilmmakerDetailsScreen({
    super.key,
    required this.apiService,
    required this.userId,
  });

  @override
  State<AdminPendingFilmmakerDetailsScreen> createState() =>
      _AdminPendingFilmmakerDetailsScreenState();
}

class _AdminPendingFilmmakerDetailsScreenState
    extends State<AdminPendingFilmmakerDetailsScreen> {
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic> _details = <String, dynamic>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final details = await widget.apiService.getPendingFilmmakerDetails(
        widget.userId,
      );
      if (!mounted) return;
      setState(() {
        _details = details;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openDocument(String link) async {
    final uri = Uri.parse(
      link.startsWith('http') ? link : '${AppConfig.baseUrl}$link',
    );

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not open document');
    }
  }

  String _formatDateTime(dynamic value) {
    if (value == null) return 'Not provided';
    try {
      final dt = DateTime.parse(value.toString()).toLocal();
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year.toString();
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      return '$day/$month/$year at $hour:$minute';
    } catch (_) {
      return value.toString();
    }
  }

  List<String> _splitLines(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return const [];

    final parts = text
        .split(RegExp(r'\r?\n|;'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    return parts.isEmpty ? [text] : parts;
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }

  Widget _detailRow(String label, dynamic value) {
    final text = (value == null || value.toString().trim().isEmpty)
        ? 'Not provided'
        : value.toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(width: AppTheme.spacing12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.35,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _multilineValue(String label, List<String> lines) {
    final content = lines.isEmpty ? ['Not provided'] : lines;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(width: AppTheme.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: content
                  .map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• '),
                          Expanded(
                            child: Text(
                              line,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    height: 1.35,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _documentCard(String title, Map<String, dynamic>? doc) {
    if (doc == null) {
      return Card(
        child: ListTile(
          title: Text(title),
          subtitle: const Text('No linked verification document'),
        ),
      );
    }

    final link = doc['documentLink']?.toString() ?? '';
    final verified = doc['verified'] == true;
    final verificationId = doc['verificationId']?.toString() ?? 'N/A';

    return Card(
      child: ListTile(
        title: Text('$title (ID #$verificationId)'),
        subtitle: Text(link.isEmpty ? 'No document link' : link),
        trailing: Text(
          verified ? 'Verified' : 'Pending',
          style: TextStyle(color: verified ? Colors.green : Colors.orange),
        ),
        onTap: link.isEmpty ? null : () => _openDocument(link),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = (_details['user'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final profile = (_details['profile'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final governmentDocument =
        _details['governmentDocument'] as Map<String, dynamic>?;
    final faDocument = _details['faDocument'] as Map<String, dynamic>?;

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Filmmaker Details')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(AppTheme.spacing16),
                    children: [
                      _sectionTitle('Account Information'),
                      const SizedBox(height: AppTheme.spacing12),
                      _detailRow('User ID', user['id']),
                      _detailRow('Username', user['username']),
                      _detailRow('Email', user['email']),
                      _detailRow('Phone', user['phone']),
                      _detailRow('Role', user['role']),
                      _detailRow('Status', user['status']),
                      _detailRow('Registered At', _formatDateTime(user['createdate'])),
                      const SizedBox(height: AppTheme.spacing16),

                      _sectionTitle('Filmmaker Profile'),
                      const SizedBox(height: AppTheme.spacing12),
                      _detailRow('Profile ID', profile['id']),
                      _detailRow('Name', profile['name']),
                      _detailRow('Age', profile['age']),
                      _detailRow('Bio', profile['bio']),
                      _multilineValue('Works', _splitLines(profile['works'])),
                      _detailRow('Government ID', profile['governmentIdText']),
                      _detailRow('Film Association ID', profile['faIdText']),
                      _detailRow(
                        'Government Verification ID',
                        profile['governmentVerificationId'],
                      ),
                      _detailRow('FA Verification ID', profile['faVerificationId']),
                      const SizedBox(height: AppTheme.spacing16),

                      _sectionTitle('Linked Documents'),
                      const SizedBox(height: AppTheme.spacing8),
                      _documentCard('Government Document', governmentDocument),
                      _documentCard('Film Association Document', faDocument),
                    ],
                  ),
                ),
    );
  }
}
