import 'dart:async';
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
  Timer? _refreshTimer;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _load(showLoading: true);
    _refreshTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) {
        _load(showLoading: false);
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _load({required bool showLoading}) async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    if (showLoading) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final data = await widget.apiService.getServerHealth();
      if (!mounted) return;
      setState(() {
        _health = data;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    } finally {
      _isRefreshing = false;
    }
  }

  String _formatDuration(dynamic secondsValue) {
    if (secondsValue == null) return 'N/A';
    final totalSeconds = secondsValue is num
        ? secondsValue.round()
        : int.tryParse(secondsValue.toString()) ?? 0;
    final duration = Duration(seconds: totalSeconds);

    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    final parts = <String>[];
    if (days > 0) parts.add('${days}d');
    if (hours > 0 || days > 0) parts.add('${hours}h');
    parts.add('${minutes}m');
    parts.add('${seconds}s');
    return parts.join(' ');
  }

  String _formatBytes(dynamic bytesValue) {
    if (bytesValue == null) return 'N/A';
    final bytes = bytesValue is num
        ? bytesValue.toDouble()
        : double.tryParse(bytesValue.toString()) ?? 0;
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    var value = bytes;
    var index = 0;
    while (value >= 1024 && index < suffixes.length - 1) {
      value /= 1024;
      index++;
    }
    return '${value.toStringAsFixed(value >= 10 || index == 0 ? 0 : 1)} ${suffixes[index]}';
  }

  double _metricPercent(dynamic value) {
    if (value == null) return 0;
    final percent = value is num
        ? value.toDouble()
        : double.tryParse(value.toString()) ?? 0;
    return percent.clamp(0, 100).toDouble();
  }

  Color _colorForPercent(double percent) {
    if (percent >= 85) return Colors.redAccent;
    if (percent >= 65) return Colors.orange;
    return Colors.green;
  }

  Widget _statusChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }

  Widget _gaugeCard({
    required String title,
    required double percent,
    required String subtitle,
    required String footer,
  }) {
    final color = _colorForPercent(percent);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            SizedBox(
              width: 124,
              height: 124,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 124,
                    height: 124,
                    child: CircularProgressIndicator(
                      value: percent / 100,
                      strokeWidth: 12,
                      backgroundColor: color.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${percent.toStringAsFixed(0)}%',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                      ),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            Text(
              footer,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppTheme.spacing12),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cpu = (_health['cpu'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final memory = (_health['memory'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final storage = (_health['storage'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final database = (_health['database'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final cpuPercent = _metricPercent(cpu['loadPercent']);
    final memoryPercent = _metricPercent(memory['percent']);
    final storagePercent = _metricPercent(storage['percent']);
    final dbStatus = database['status']?.toString() ?? 'unknown';
    final dbColor = dbStatus == 'connected' ? Colors.green : Colors.redAccent;

    return Scaffold(
      appBar: AppBar(title: const Text('Server Health')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: () => _load(showLoading: false),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = constraints.maxWidth >= 700
                          ? (constraints.maxWidth - AppTheme.spacing12 * 2) / 3
                          : constraints.maxWidth;

                      return ListView(
                        padding: const EdgeInsets.all(AppTheme.spacing16),
                        children: [
                          Text(
                            'Live System Status',
                            style:
                                Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                          ),
                          const SizedBox(height: AppTheme.spacing8),
                          Text(
                            'Auto-refreshes every 2 seconds',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: AppTheme.spacing16),
                          Wrap(
                            spacing: AppTheme.spacing12,
                            runSpacing: AppTheme.spacing12,
                            children: [
                              SizedBox(
                                width: cardWidth,
                                child: _gaugeCard(
                                  title: 'CPU Load',
                                  percent: cpuPercent,
                                  subtitle: '${cpu['cores'] ?? 'N/A'} cores',
                                  footer:
                                      '${cpu['loadAverage'] ?? 'N/A'} load average',
                                ),
                              ),
                              SizedBox(
                                width: cardWidth,
                                child: _gaugeCard(
                                  title: 'RAM Load',
                                  percent: memoryPercent,
                                  subtitle: 'Memory usage',
                                  footer:
                                      '${_formatBytes(memory['usedBytes'])} / ${_formatBytes(memory['totalBytes'])}',
                                ),
                              ),
                              SizedBox(
                                width: cardWidth,
                                child: _gaugeCard(
                                  title: 'Storage Usage',
                                  percent: storagePercent,
                                  subtitle: 'Disk usage',
                                  footer:
                                      '${_formatBytes(storage['usedBytes'])} / ${_formatBytes(storage['totalBytes'])}',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTheme.spacing16),
                          _infoCard(
                            'Uptime and Status',
                            [
                              _statusChip(
                                'App Uptime',
                                _formatDuration(_health['appUptimeSeconds']),
                                AppTheme.primaryColor,
                              ),
                              const SizedBox(height: AppTheme.spacing8),
                              _statusChip(
                                'System Uptime',
                                _formatDuration(_health['systemUptimeSeconds']),
                                Colors.blue,
                              ),
                              const SizedBox(height: AppTheme.spacing8),
                              _statusChip(
                                'Database',
                                dbStatus.toUpperCase(),
                                dbColor,
                              ),
                              const SizedBox(height: AppTheme.spacing8),
                              Text(
                                'Last updated: ${_health['timestamp'] ?? 'N/A'}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
    );
  }
}
