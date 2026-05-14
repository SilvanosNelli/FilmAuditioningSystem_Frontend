import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_config.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import 'admin_pending_filmmaker_details_screen.dart';

class AdminPendingFilmmakersScreen extends StatefulWidget {
  final ApiService apiService;
  final Future<void> Function()? onUpdated;

  const AdminPendingFilmmakersScreen({
    super.key,
    required this.apiService,
    this.onUpdated,
  });

  @override
  State<AdminPendingFilmmakersScreen> createState() =>
      _AdminPendingFilmmakersScreenState();
}

class _AdminPendingFilmmakersScreenState
    extends State<AdminPendingFilmmakersScreen> {
  bool _isLoading = false;
  String? _error;
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _verificationDocuments = [];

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
      final filmmakers = await widget.apiService.getPendingFilmmakers();
      final documents = await widget.apiService
          .getPendingVerificationDocuments();
      if (!mounted) return;
      setState(() {
        _items = filmmakers;
        _verificationDocuments = documents;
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

  Future<void> _approve(int id) async {
    try {
      await widget.apiService.approveFilmmaker(id);
      await _load();
      await widget.onUpdated?.call();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Filmmaker approved')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Approve failed: $e')));
    }
  }

  Future<void> _reject(int id) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Filmmaker'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(labelText: 'Reason (optional)'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await widget.apiService.rejectFilmmaker(
        id,
        reason: reasonController.text.trim(),
      );
      await _load();
      await widget.onUpdated?.call();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Filmmaker rejected')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Reject failed: $e')));
    }
  }

  List<Map<String, dynamic>> _documentsForUser(int userId) {
    return _verificationDocuments.where((doc) {
      final docUserId = doc['userId'] ?? doc['user_id'];
      if (docUserId is int) return docUserId == userId;
      if (docUserId is num) return docUserId.toInt() == userId;
      return false;
    }).toList();
  }

  Future<void> _openDocument(String link) async {
    final uri = Uri.parse(
      link.startsWith('http') ? link : '${AppConfig.baseUrl}$link',
    );

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not open document');
    }
  }

  Widget _buildDocumentPreview(List<Map<String, dynamic>> documents) {
    if (documents.isEmpty) {
      return Text(
        'No verification documents uploaded yet.',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Documents', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppTheme.spacing8),
        ...documents.map((doc) {
          final verificationId =
              (doc['verificationId'] ?? doc['verification_id'])?.toString() ??
              'N/A';
          final link = doc['documentLink']?.toString() ?? '';
          final verified = doc['verified'] == true;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.spacing8),
            child: InkWell(
              onTap: link.isEmpty ? null : () => _openDocument(link),
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.spacing12),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                  border: Border.all(
                    color: verified
                        ? Colors.green.withValues(alpha: 0.35)
                        : Theme.of(context).dividerColor,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          verified
                              ? Icons.verified
                              : Icons.description_outlined,
                          size: 18,
                          color: verified
                              ? Colors.green
                              : AppTheme.primaryColor,
                        ),
                        const SizedBox(width: AppTheme.spacing8),
                        Expanded(
                          child: Text(
                            'Verification #$verificationId',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                        Text(
                          verified ? 'Verified' : 'Pending',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: verified ? Colors.green : Colors.orange,
                              ),
                        ),
                      ],
                    ),
                    if (link.isNotEmpty) ...[
                      const SizedBox(height: AppTheme.spacing8),
                      Text(
                        link,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppTheme.spacing4),
                    Text(
                      'Tap to open document',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pending Filmmakers')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : RefreshIndicator(
              onRefresh: _load,
              child: _items.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 160),
                        Center(child: Text('No pending filmmakers')),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppTheme.spacing16),
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final row = _items[index];
                        final id = row['id'] as int;
                        final username =
                            row['username']?.toString() ?? 'Unknown';
                        final email = row['email']?.toString() ?? 'No email';
                        final documents = _documentsForUser(id);

                        return Card(
                          margin: const EdgeInsets.only(
                            bottom: AppTheme.spacing12,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AdminPendingFilmmakerDetailsScreen(
                                    apiService: widget.apiService,
                                    userId: id,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(AppTheme.spacing16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    username,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppTheme.spacing4),
                                  Text(email),
                                  const SizedBox(height: AppTheme.spacing8),
                                  Text(
                                    'Tap to view full registration details',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: AppTheme.spacing12),
                                  _buildDocumentPreview(documents),
                                  const SizedBox(height: AppTheme.spacing12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => _reject(id),
                                          child: const Text('Reject'),
                                        ),
                                      ),
                                      const SizedBox(width: AppTheme.spacing12),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => _approve(id),
                                          child: const Text('Approve'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
