import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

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
      final rows = await widget.apiService.getPendingFilmmakers();
      if (!mounted) return;
      setState(() {
        _items = rows;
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Filmmaker approved')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Approve failed: $e')),
      );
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
          decoration: const InputDecoration(
            labelText: 'Reason (optional)',
          ),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Filmmaker rejected')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reject failed: $e')),
      );
    }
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
                            final username = row['username']?.toString() ?? 'Unknown';
                            final email = row['email']?.toString() ?? 'No email';

                            return Card(
                              margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
                              child: Padding(
                                padding: const EdgeInsets.all(AppTheme.spacing16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      username,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: AppTheme.spacing4),
                                    Text(email),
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
                            );
                          },
                        ),
                ),
    );
  }
}
