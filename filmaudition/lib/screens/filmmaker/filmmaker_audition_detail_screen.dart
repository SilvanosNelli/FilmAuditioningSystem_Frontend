import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/user_models.dart';
import '../../services/api_service.dart';
import 'filmmaker_talent_detail_screen.dart';

class FilmmakerAuditionDetailScreen extends StatefulWidget {
  final Audition audition;

  const FilmmakerAuditionDetailScreen({super.key, required this.audition});

  @override
  State<FilmmakerAuditionDetailScreen> createState() => _FilmmakerAuditionDetailScreenState();
}

class _FilmmakerAuditionDetailScreenState extends State<FilmmakerAuditionDetailScreen> {
  final ApiService _api = ApiService();
  bool _loading = true;
  String? _error;
  List<ApplicationItem> _applications = [];
  late Audition _audition;

  @override
  void initState() {
    super.initState();
    _audition = widget.audition;
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      // Reload both audition and applications to ensure fresh state
      final auditionFuture = _api.getAuditionById(_audition.auditionId);
      final appsFuture = _api.getAuditionApplications(_audition.auditionId);
      final results = await Future.wait([auditionFuture, appsFuture]);
      final updatedAudition = results[0] as Audition;
      final apps = results[1] as List<ApplicationItem>;
      
      if (!mounted) return;
      setState(() {
        _audition = updatedAudition;
        _applications = apps;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  String _statusLabel() {
    final now = DateTime.now();
    final end = DateTime.tryParse(_audition.endDate);
    if (end == null) return 'Active';
    if (end.isBefore(now)) return 'Ended';
    if (_audition.applicationsClosed) return 'Applications Closed';
    return 'Active';
  }

  @override
  Widget build(BuildContext context) {
    final a = _audition;
    return Scaffold(
      appBar: AppBar(title: Text(a.title)),
      body: SafeArea(
        child: _loading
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
                                Text(a.title, style: Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: AppTheme.spacing8),
                                if (a.role != null) Text('Role: ${a.role}'),
                                const SizedBox(height: AppTheme.spacing8),
                                Text('Dates: ${a.startDate} - ${a.endDate}'),
                                const SizedBox(height: AppTheme.spacing8),
                                const SizedBox(height: AppTheme.spacing8),
                                Text('Status: ${_statusLabel()}'),
                                const SizedBox(height: AppTheme.spacing8),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: a.applicationsClosed,
                                  title: const Text('Applications closed'),
                                  subtitle: const Text('Talents will not be able to apply while this is enabled.'),
                                  onChanged: (value) async {
                                    try {
                                      final updated = await _api.updateAudition(
                                        id: a.auditionId,
                                        applicationsClosed: value,
                                      );
                                      if (!mounted) return;
                                      setState(() {
                                        _audition = updated;
                                      });
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value ? 'Applications closed' : 'Applications reopened')));
                                    } catch (e) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update: $e')));
                                    }
                                  },
                                ),
                                if (a.requirements != null && a.requirements!.isNotEmpty) ...[
                                  const SizedBox(height: AppTheme.spacing12),
                                  Text('Requirements', style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: AppTheme.spacing8),
                                  Text(a.requirements!),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacing16),
                        if (_audition.applicationsClosed) ...[
                          Text('Shortlisted Candidates', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: AppTheme.spacing12),
                          if (_applications.where((app) => app.status.toUpperCase() == 'SHORTLISTED').isEmpty)
                            Text('No shortlisted candidates')
                          else
                            Column(
                              children: _applications
                                  .where((app) => app.status.toUpperCase() == 'SHORTLISTED')
                                  .map((app) => _buildApplicationTile(app))
                                  .toList(),
                            ),
                          const SizedBox(height: AppTheme.spacing16),
                        ],
                        Text('Applications', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: AppTheme.spacing12),
                        if (_applications.isEmpty)
                          Text('No applications yet')
                        else
                          Column(
                            children: _applications
                                .where((app) => app.status.toUpperCase() != 'SHORTLISTED' || !_audition.applicationsClosed)
                                .map((app) => _buildApplicationTile(app))
                                .toList(),
                          ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildApplicationTile(ApplicationItem app) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing12),
        child: Row(
          children: [
            Expanded(
              child: ListTile(
                title: Text(app.talentName ?? 'Talent'),
                subtitle: Text(app.talentExperiences ?? ''),
                onTap: () {
                  if (app.talentUserId != null) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => FilmmakerTalentDetailScreen(profileId: app.talentId, userId: app.talentUserId!, initialName: app.talentName)));
                  }
                },
              ),
            ),
            Column(
              children: [
                ElevatedButton(
                  onPressed: app.status.toUpperCase() == 'SHORTLISTED' ? null : () => _confirmShortlist(app.applicationId),
                  child: const Text('Shortlist'),
                ),
                const SizedBox(height: AppTheme.spacing8),
                OutlinedButton(
                  onPressed: () => _confirmReject(app.applicationId),
                  child: const Text('Reject'),
                ),
                const SizedBox(height: AppTheme.spacing8),
                if (app.status.toUpperCase() == 'SHORTLISTED' && _audition.applicationsClosed)
                  TextButton(
                    onPressed: () => _startSchedule(app.applicationId),
                    child: const Text('Schedule'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmShortlist(int applicationId) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Shortlist Application'),
      content: const Text('Are you sure you want to shortlist this application?'),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Shortlist'))],
    ));
    if (ok == true) {
      try {
        await _api.shortlistApplication(applicationId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application shortlisted')));
        await _load();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to shortlist: $e')));
      }
    }
  }

  void _confirmReject(int applicationId) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Reject Application'),
      content: const Text('Are you sure you want to reject this application?'),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reject'))],
    ));
    if (ok == true) {
      try {
        await _api.rejectApplication(applicationId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application rejected')));
        await _load();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to reject: $e')));
      }
    }
  }

  void _startSchedule(int applicationId) async {
    DateTime? selectedDate;
    TimeOfDay? selectedTime;
    final linkController = TextEditingController();

    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Schedule Interview'),
      content: StatefulBuilder(
        builder: (context, setDialogState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setDialogState(() => selectedDate = picked);
                }
              },
              child: Text(selectedDate == null ? 'Pick date' : '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}'),
            ),
            const SizedBox(height: AppTheme.spacing8),
            OutlinedButton(
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (picked != null) {
                  setDialogState(() => selectedTime = picked);
                }
              },
              child: Text(selectedTime == null ? 'Pick time' : selectedTime!.format(context)),
            ),
            const SizedBox(height: AppTheme.spacing12),
            TextField(
              controller: linkController,
              decoration: const InputDecoration(hintText: 'Interview link (required)'),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Schedule'))],
    ));
    if (ok == true) {
      if (selectedDate == null || selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pick both date and time')));
        return;
      }
      final link = linkController.text.trim();
      if (link.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Interview link is required')));
        return;
      }
      try {
        final interviewDate = DateTime(
          selectedDate!.year,
          selectedDate!.month,
          selectedDate!.day,
          selectedTime!.hour,
          selectedTime!.minute,
        ).toUtc().toIso8601String();
        await _api.scheduleInterview(
          applicationId,
          interviewDate,
          interviewLink: link,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Interview scheduled')));
        await _load();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to schedule: $e')));
      }
    }
  }
}
