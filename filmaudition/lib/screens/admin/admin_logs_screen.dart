import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class AdminLogsScreen extends StatefulWidget {
  final ApiService apiService;

  const AdminLogsScreen({
    super.key,
    required this.apiService,
  });

  @override
  State<AdminLogsScreen> createState() => _AdminLogsScreenState();
}

class _AdminLogsScreenState extends State<AdminLogsScreen> {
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
      final rows = await widget.apiService.getAdminActivityLogs(limit: 100);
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

  String _formatTime(dynamic raw) {
    if (raw == null) return 'Unknown time';
    try {
      final dt = DateTime.parse(raw.toString()).toLocal();
      final month = dt.month.toString().padLeft(2, '0');
      final day = dt.day.toString().padLeft(2, '0');
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      return '${dt.year}-$month-$day $hour:$minute';
    } catch (_) {
      return raw.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Activity Logs')),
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
                            Center(child: Text('No admin logs yet')),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppTheme.spacing16),
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            final title =
                                item['title']?.toString() ?? 'Activity';
                            final description =
                                item['description']?.toString() ?? '';
                            final type = item['type']?.toString() ?? 'SYSTEM';
                            final actor =
                                item['performerUsername']?.toString() ?? 'Unknown';
                            final timestamp = _formatTime(item['timestamp']);

                            return Card(
                              margin: const EdgeInsets.only(
                                bottom: AppTheme.spacing12,
                              ),
                              child: ListTile(
                                title: Text(title),
                                subtitle: Text(
                                  '$type • by $actor • $timestamp\n$description',
                                ),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}
