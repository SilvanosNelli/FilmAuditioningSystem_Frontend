import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/user_models.dart';

// Filmmaker opportunities now connect to the API

class FilmmakerOpportunitiesScreen extends StatefulWidget {
  const FilmmakerOpportunitiesScreen({super.key});

  @override
  State<FilmmakerOpportunitiesScreen> createState() =>
      _FilmmakerOpportunitiesScreenState();
}

class _FilmmakerOpportunitiesScreenState
    extends State<FilmmakerOpportunitiesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _errorMessage;
  List<Audition> _active = [];
  List<Audition> _history = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Opportunities'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Center(child: Text(_errorMessage!))
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildActiveTab(),
                      _buildHistoryTab(),
                    ],
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateOpportunityDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildActiveTab() {
    if (_active.isEmpty) return Center(child: Text('No active opportunities'));

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: _active.length,
        itemBuilder: (context, index) {
          final a = _active[index];
          return Card(
            margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.title, style: Theme.of(context).textTheme.titleMedium),
                  if (a.role != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppTheme.spacing8),
                      child: Text(a.role!),
                    ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text('${a.startDate} - ${a.endDate}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryTab() {
    if (_history.isEmpty) return Center(child: Text('No past opportunities'));

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final a = _history[index];
          return Card(
            margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.title, style: Theme.of(context).textTheme.titleMedium),
                  if (a.role != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppTheme.spacing8),
                      child: Text(a.role!),
                    ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text('${a.startDate} - ${a.endDate}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _loadData() async {
    setState((){
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auditions = await _apiService.getMyAuditions();
      if (!mounted) return;
      setState((){
        final now = DateTime.now();
        _active = auditions.where((a) {
          final end = DateTime.tryParse(a.endDate);
          if (end == null) return true;
          return end.isAfter(now) || end.isAtSameMomentAs(now);
        }).toList();

        _history = auditions.where((a) {
          final end = DateTime.tryParse(a.endDate);
          if (end == null) return false;
          return end.isBefore(now);
        }).toList();

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState((){
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showCreateOpportunityDialog() {
    final titleController = TextEditingController();
    final roleController = TextEditingController();
    final descriptionController = TextEditingController();
    final requirementsController = TextEditingController();
    DateTime startDate = DateTime.now();
    DateTime endDate = DateTime.now().add(const Duration(days: 7));

    String formatDate(DateTime date) {
      final y = date.year.toString().padLeft(4, '0');
      final m = date.month.toString().padLeft(2, '0');
      final d = date.day.toString().padLeft(2, '0');
      return '$y-$m-$d';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create Opportunity'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    hintText: 'Lead actor audition',
                  ),
                ),
                const SizedBox(height: AppTheme.spacing12),
                TextField(
                  controller: roleController,
                  decoration: const InputDecoration(
                    labelText: 'Role',
                    hintText: 'Main role',
                  ),
                ),
                const SizedBox(height: AppTheme.spacing12),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                  ),
                ),
                const SizedBox(height: AppTheme.spacing12),
                TextField(
                  controller: requirementsController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Requirements',
                  ),
                ),
                const SizedBox(height: AppTheme.spacing12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: startDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setDialogState(() => startDate = picked);
                            if (endDate.isBefore(startDate)) {
                              setDialogState(() => endDate = startDate);
                            }
                          }
                        },
                        child: Text('Start: ${formatDate(startDate)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacing8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: endDate,
                            firstDate: startDate,
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setDialogState(() => endDate = picked);
                          }
                        },
                        child: Text('End: ${formatDate(endDate)}'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                if (title.length < 3) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(content: Text('Title must be at least 3 characters')),
                  );
                  return;
                }

                try {
                  await _apiService.createAudition(
                    title: title,
                    startDate: formatDate(startDate),
                    endDate: formatDate(endDate),
                    role: roleController.text.trim(),
                    description: descriptionController.text.trim(),
                    requirements: requirementsController.text.trim(),
                  );
                  if (!mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(content: Text('Opportunity created successfully')),
                  );
                  await _loadData();
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(content: Text('Unable to create opportunity: $e')),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
