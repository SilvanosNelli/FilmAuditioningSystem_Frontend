import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class AdminVerificationScreen extends StatefulWidget {
  final ApiService apiService;
  final Future<void> Function()? onUpdated;

  const AdminVerificationScreen({
    super.key,
    required this.apiService,
    this.onUpdated,
  });

  @override
  State<AdminVerificationScreen> createState() => _AdminVerificationScreenState();
}

class _AdminVerificationScreenState extends State<AdminVerificationScreen> {
  bool _isLoading = false;
  String? _error;
  List<Map<String, dynamic>> _documents = [];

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
      final docs = await widget.apiService.getPendingVerificationDocuments();
      if (!mounted) return;
      setState(() {
        _documents = docs;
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

  Future<void> _verify(int id) async {
    try {
      await widget.apiService.verifyDocument(id);
      await _load();
      await widget.onUpdated?.call();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document verified')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification failed: $e')),
      );
    }
  }

  Future<void> _reject(int id) async {
    try {
      await widget.apiService.rejectDocument(id);
      await _load();
      await widget.onUpdated?.call();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document rejected')),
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
      appBar: AppBar(title: const Text('Verification Queue')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _documents.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 160),
                            Center(child: Text('No pending verification docs')),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppTheme.spacing16),
                          itemCount: _documents.length,
                          itemBuilder: (context, index) {
                            final doc = _documents[index];
                            final id = doc['verificationId'] as int;
                            final username = doc['username']?.toString() ?? 'Unknown user';
                            final link = doc['documentLink']?.toString() ?? '';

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
                                    const SizedBox(height: AppTheme.spacing8),
                                    if (link.isNotEmpty)
                                      SelectableText(link),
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
                                            onPressed: () => _verify(id),
                                            child: const Text('Verify'),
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
