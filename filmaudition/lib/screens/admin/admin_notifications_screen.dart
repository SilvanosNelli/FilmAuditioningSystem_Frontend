import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class AdminNotificationsScreen extends StatefulWidget {
  final ApiService apiService;

  const AdminNotificationsScreen({
    super.key,
    required this.apiService,
  });

  @override
  State<AdminNotificationsScreen> createState() => _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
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
      final rows = await widget.apiService.getAdminNotifications();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Notifications')),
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
                            Center(child: Text('No notifications')),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppTheme.spacing16),
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            final title = item['title']?.toString() ?? 'Notification';
                            final desc = item['description']?.toString() ?? '';
                            final type = item['type']?.toString() ?? 'SYSTEM';

                            return Card(
                              margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
                              child: ListTile(
                                title: Text(title),
                                subtitle: Text('$type\n$desc'),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}
