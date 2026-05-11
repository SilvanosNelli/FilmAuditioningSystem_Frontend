import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';

class AdminServerHealthScreen extends StatefulWidget {
  final ApiService apiService;

  const AdminServerHealthScreen({
    super.key,
    required this.apiService,
  });

  @override
  State<AdminServerHealthScreen> createState() => _AdminServerHealthScreenState();
}

class _AdminServerHealthScreenState extends State<AdminServerHealthScreen> {
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic> _health = {};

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
      final data = await widget.apiService.getServerHealth();
      if (!mounted) return;
      setState(() {
        _health = data;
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
      appBar: AppBar(title: const Text('Server Health')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(AppTheme.spacing16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spacing16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Uptime',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppTheme.spacing8),
                              Text('${_health['uptime'] ?? 'N/A'} seconds'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.spacing16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Timestamp',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppTheme.spacing8),
                              Text('${_health['timestamp'] ?? 'N/A'}'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
