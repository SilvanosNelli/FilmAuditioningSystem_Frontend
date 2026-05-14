import 'dart:async';
import 'package:flutter/material.dart';
import '../../config/app_config.dart';
import '../../config/app_theme.dart';
import '../../models/user_models.dart';
import '../../services/api_service.dart';
import 'package:filmaudition/screens/filmmaker/filmmaker_talent_detail_screen.dart';

class FilmmakerTalentsScreen extends StatefulWidget {
  const FilmmakerTalentsScreen({super.key});

  @override
  State<FilmmakerTalentsScreen> createState() => _FilmmakerTalentsScreenState();
}

class _FilmmakerTalentsScreenState extends State<FilmmakerTalentsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ApiService _apiService = ApiService();
  List<TalentProfile> _talents = [];
  bool _isLoading = false;
  String? _errorMessage;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _loadTalents();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _loadTalents(search: query.trim().isEmpty ? null : query.trim());
    });
  }

  Future<void> _loadTalents({String? search}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await _apiService.getTalents(search: search);
      if (!mounted) return;
      setState(() {
        _talents = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search talents...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                        )
                      : null,
                ),
              ),
            ),

            // Talents List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? _buildErrorState()
                      : _talents.isEmpty
                          ? _buildEmptyState()
                          : RefreshIndicator(
                              onRefresh: () => _loadTalents(
                                search: _searchController.text.trim().isEmpty
                                    ? null
                                    : _searchController.text.trim(),
                              ),
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spacing16,
                                ),
                                itemCount: _talents.length,
                                itemBuilder: (context, index) {
                                  return _buildTalentCard(_talents[index]);
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  String? _resolveProfilePictureUrl(String? url) {
    if (url == null || url.isEmpty) {
      return null;
    }

    return url.startsWith('http') ? url : '${AppConfig.baseUrl}$url';
  }

  Widget _buildTalentCard(TalentProfile talent) {
    final name = talent.name?.trim().isNotEmpty == true
        ? talent.name!
        : 'Talent';
    final subtitleParts = <String>[];
    if (talent.gender != null && talent.gender!.isNotEmpty) {
      subtitleParts.add(talent.gender!);
    }
    if (talent.age != null) {
      subtitleParts.add('Age ${talent.age}');
    }

    final latestWork = talent.latestWork?.trim();
    final profilePictureUrl = _resolveProfilePictureUrl(talent.profilePictureUrl);

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
      child: ListTile(
        leading: profilePictureUrl == null
            ? CircleAvatar(
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                child: const Icon(Icons.person_outline),
              )
            : CircleAvatar(
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                child: ClipOval(
                  child: Image.network(
                    profilePictureUrl,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.person_outline,
                    ),
                  ),
                ),
              ),
        title: Text(name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              subtitleParts.isEmpty ? 'Talent profile' : subtitleParts.join(' • '),
            ),
            if (latestWork != null && latestWork.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  latestWork,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => _openTalentDetail(talent),
      ),
    );
  }

  void _openTalentDetail(TalentProfile talent) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FilmmakerTalentDetailScreen(
          profileId: talent.id,
          userId: talent.userId,
          initialName: talent.name,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No talents found',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppTheme.spacing12),
            Text(
              'Failed to load talents',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppTheme.spacing8),
            Text(
              _errorMessage ?? 'Please try again.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            ElevatedButton(
              onPressed: _loadTalents,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
