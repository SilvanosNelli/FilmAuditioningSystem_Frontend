import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/api_service.dart';
import 'admin_create_admin_screen.dart';

class AdminUserManagementScreen extends StatefulWidget {
  final ApiService apiService;
  final Future<void> Function()? onUpdated;

  const AdminUserManagementScreen({
    super.key,
    required this.apiService,
    this.onUpdated,
  });

  @override
  State<AdminUserManagementScreen> createState() =>
      _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends State<AdminUserManagementScreen> {
  bool _isLoading = false;
  String? _error;
  List<Map<String, dynamic>> _users = [];
  final TextEditingController _searchController = TextEditingController();
  String _role = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final users = await widget.apiService.getAdminUsers(
        role: _role.isEmpty ? null : _role,
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _users = users;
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

  Future<void> _performAction(
    int userId,
    String action,
    Future<void> Function() callback,
  ) async {
    try {
      await callback();
      await _load();
      await widget.onUpdated?.call();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User $action successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to $action user: $e')),
      );
    }
  }

  Future<String?> _askReason(String title) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Reason (optional)'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            tooltip: 'Create Admin User',
            onPressed: () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (_) => AdminCreateAdminScreen(
                        apiService: widget.apiService,
                        onCreated: () async {
                          await _load();
                          await widget.onUpdated?.call();
                        },
                      ),
                    ),
                  )
                  .then((_) => _load());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search users',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (_) => _load(),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing8),
                DropdownButton<String>(
                  value: _role,
                  items: const [
                    DropdownMenuItem(value: '', child: Text('All')),
                    DropdownMenuItem(value: 'ADMIN', child: Text('Admin')),
                    DropdownMenuItem(value: 'FILMMAKER', child: Text('Filmmaker')),
                    DropdownMenuItem(value: 'TALENT', child: Text('Talent')),
                  ],
                  onChanged: (value) {
                    setState(() => _role = value ?? '');
                    _load();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!))
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: _users.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 160),
                                  Center(child: Text('No users found')),
                                ],
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  AppTheme.spacing16,
                                  0,
                                  AppTheme.spacing16,
                                  AppTheme.spacing16,
                                ),
                                itemCount: _users.length,
                                itemBuilder: (context, index) {
                                  final user = _users[index];
                                  final id = user['id'] as int;
                                  final username = user['username']?.toString() ?? 'Unknown';
                                  final email = user['email']?.toString() ?? 'No email';
                                  final role = user['role']?.toString() ?? 'N/A';
                                  final status = user['status']?.toString() ?? 'N/A';

                                  return Card(
                                    margin: const EdgeInsets.only(
                                      bottom: AppTheme.spacing12,
                                    ),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(
                                        AppTheme.spacing12,
                                      ),
                                      title: Text(username),
                                      subtitle: Text('$email\n$role • $status'),
                                      isThreeLine: true,
                                      trailing: PopupMenuButton<String>(
                                        onSelected: (value) async {
                                          if (value == 'activate') {
                                            await _performAction(
                                              id,
                                              'activate',
                                              () => widget.apiService.activateUser(id),
                                            );
                                          } else if (value == 'suspend') {
                                            final reason = await _askReason('Suspend user');
                                            if (reason == null) return;
                                            await _performAction(
                                              id,
                                              'suspend',
                                              () => widget.apiService.suspendUser(id, reason: reason),
                                            );
                                          } else if (value == 'delete') {
                                            final reason = await _askReason('Delete user');
                                            if (reason == null) return;
                                            await _performAction(
                                              id,
                                              'delete',
                                              () => widget.apiService.deleteUser(id, reason: reason),
                                            );
                                          }
                                        },
                                        itemBuilder: (context) {
                                          final items = <PopupMenuEntry<String>>[];
                                          final st = status.toLowerCase();

                                          // Show 'Activate' only when the user is suspended
                                          if (st == 'suspended' || st.contains('suspend')) {
                                            items.add(const PopupMenuItem(
                                              value: 'activate',
                                              child: Text('Activate'),
                                            ));
                                          }

                                          // Show 'Suspend' only for active users
                                          if (st == 'active' || st.contains('active')) {
                                            items.add(const PopupMenuItem(
                                              value: 'suspend',
                                              child: Text('Suspend'),
                                            ));
                                          }

                                          // Always allow delete
                                          items.add(const PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete'),
                                          ));

                                          return items;
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
          ),
        ],
      ),
    );
  }
}
