import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../config/app_theme.dart';
import '../../config/app_config.dart';
import '../../models/user_models.dart';
import '../../services/api_service.dart';

class FilmmakerTalentDetailScreen extends StatefulWidget {
  final int profileId;
  final int userId;
  final String? initialName;

  const FilmmakerTalentDetailScreen({
    super.key,
    required this.profileId,
    required this.userId,
    this.initialName,
  });

  @override
  State<FilmmakerTalentDetailScreen> createState() =>
      _FilmmakerTalentDetailScreenState();
}

class _FilmmakerTalentDetailScreenState
    extends State<FilmmakerTalentDetailScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  String? _errorMessage;
  TalentProfile? _profile;
  List<PortfolioItem> _portfolio = [];
  final Map<int, Future<_MediaInfo?>> _mediaInfoFutures = {};

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _apiService.getTalentProfileById(widget.profileId),
        _apiService.getPortfolioByUserId(widget.userId),
      ]);

      if (!mounted) return;
      _mediaInfoFutures.clear();
      setState(() {
        _profile = results[0] as TalentProfile;
        _portfolio = results[1] as List<PortfolioItem>;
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
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(widget.initialName ?? 'Talent Profile'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorState()
              : _profile == null
                  ? _buildEmptyState('Talent profile not found')
                  : RefreshIndicator(
                      onRefresh: _loadDetail,
                      child: ListView(
                        padding: const EdgeInsets.all(AppTheme.spacing16),
                        children: [
                          _buildHeaderCard(_profile!),
                          const SizedBox(height: AppTheme.spacing16),
                          _buildBioCard(_profile!),
                          const SizedBox(height: AppTheme.spacing16),
                          _buildSkillsCard(_profile!),
                          const SizedBox(height: AppTheme.spacing16),
                          _buildPortfolioSection(),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildHeaderCard(TalentProfile profile) {
    final colors = Theme.of(context).colorScheme;
    final name = profile.name?.trim().isNotEmpty == true
        ? profile.name!
        : 'Talent';

    final subtitleParts = <String>[];
    if (profile.username != null && profile.username!.isNotEmpty) {
      subtitleParts.add('@${profile.username}');
    }
    if (profile.gender != null && profile.gender!.isNotEmpty) {
      subtitleParts.add(profile.gender!);
    }
    if (profile.age != null) {
      subtitleParts.add('Age ${profile.age}');
    }

    String? _resolveProfilePictureUrl(String? url) {
      if (url == null || url.isEmpty) return null;
      return url.startsWith('http') ? url : '${AppConfig.baseUrl}$url';
    }

    final picUrl = _resolveProfilePictureUrl(profile.profilePictureUrl);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (picUrl == null)
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.primary.withOpacity(0.12),
                child: Icon(Icons.person_outline, color: colors.primary),
              )
            else
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary.withOpacity(0.12),
                ),
                child: ClipOval(
                  child: Image.network(
                    picUrl,
                    fit: BoxFit.cover,
                    width: 56,
                    height: 56,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.person_outline,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
            const SizedBox(width: AppTheme.spacing12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colors.onBackground,
                        ),
                  ),
                  if (subtitleParts.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppTheme.spacing4),
                      child: Text(
                        subtitleParts.join(' • '),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBioCard(TalentProfile profile) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onBackground,
                  ),
            ),
            const SizedBox(height: AppTheme.spacing8),
            Text(
              profile.bio?.trim().isNotEmpty == true
                  ? profile.bio!
                  : 'No bio provided.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            if (_portfolio.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spacing12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _portfolio.map((item) {
                    final role = item.role?.trim();
                    final title = item.title.trim();
                    final text = [
                      if (role != null && role.isNotEmpty) 'As $role',
                      if (title.isNotEmpty) 'in $title',
                    ].join(' ');
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppTheme.spacing8),
                      child: Text(
                        text.isEmpty ? item.title : '$text.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    );
                  }).toList(),
                ),
              )
            else if (profile.experiences != null &&
                profile.experiences!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppTheme.spacing12),
                child: Text(
                  profile.experiences!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsCard(TalentProfile profile) {
    final colors = Theme.of(context).colorScheme;
    final skills = profile.skills
        .map((skill) => skill.skillName)
        .whereType<String>()
        .where((name) => name.trim().isNotEmpty)
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Skills',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onBackground,
                  ),
            ),
            const SizedBox(height: AppTheme.spacing8),
            if (skills.isEmpty)
              Text(
                'No skills listed.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              )
            else
              Wrap(
                spacing: AppTheme.spacing8,
                runSpacing: AppTheme.spacing8,
                children: skills
                    .map(
                      (skill) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacing12,
                          vertical: AppTheme.spacing8,
                        ),
                        decoration: BoxDecoration(
                          color: colors.secondary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusSmall,
                          ),
                        ),
                        child: Text(
                          skill,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: colors.secondary,
                              ),
                        ),
                      ),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortfolioSection() {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Portfolio',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: colors.onBackground,
              ),
        ),
        const SizedBox(height: AppTheme.spacing12),
        if (_portfolio.isEmpty)
          Text(
            'No portfolio items yet.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          )
        else
          Column(
            children: _portfolio
                .map(
                  (item) => Card(
                    margin: const EdgeInsets.only(bottom: AppTheme.spacing12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(AppTheme.spacing16),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: colors.primary.withOpacity(0.12),
                                  borderRadius:
                                      BorderRadius.circular(AppTheme.radiusSmall),
                                ),
                                child: Icon(
                                  Icons.movie_creation_outlined,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(width: AppTheme.spacing12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: colors.onBackground,
                                          ),
                                    ),
                                    if (item.role != null && item.role!.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: AppTheme.spacing4,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppTheme.spacing8,
                                            vertical: AppTheme.spacing4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colors.secondary
                                                .withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(
                                              AppTheme.radiusSmall,
                                            ),
                                          ),
                                          child: Text(
                                            item.role!,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: colors.secondary,
                                                ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildMediaPreview(item),
                        if (item.description != null &&
                            item.description!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.all(AppTheme.spacing16),
                            child: Text(
                              item.description!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildMediaPreview(PortfolioItem item) {
    final colors = Theme.of(context).colorScheme;

    if (item.mediaId == null) {
      return Container(
        height: 220,
        width: double.infinity,
        color: colors.surfaceVariant,
        child: Icon(
          Icons.image_outlined,
          size: 48,
          color: colors.onSurfaceVariant,
        ),
      );
    }

    final future = _mediaInfoFutures.putIfAbsent(
      item.mediaId!,
      () => _fetchMediaInfo(item.mediaId!),
    );

    return FutureBuilder<_MediaInfo?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 220,
            width: double.infinity,
            color: colors.surfaceVariant,
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final info = snapshot.data;
        if (info == null || info.url.isEmpty) {
          return Container(
            height: 220,
            width: double.infinity,
            color: colors.surfaceVariant,
            child: Icon(
              Icons.broken_image_outlined,
              size: 48,
              color: colors.onSurfaceVariant,
            ),
          );
        }

        if (info.type.toLowerCase().startsWith('video')) {
          return _VideoPreview(url: info.url);
        }

        return GestureDetector(
          onTap: () => _showImagePreview(info.url),
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: Image.network(
              info.url,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: colors.surfaceVariant,
                child: Icon(
                  Icons.broken_image_outlined,
                  size: 48,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<_MediaInfo?> _fetchMediaInfo(int mediaId) async {
    try {
      final data = await _apiService.getMediaById(mediaId);
      final url = data['url'] as String?;
      final type = data['type'] as String? ?? '';
      if (url == null || url.isEmpty) return null;
      return _MediaInfo(
        url: url,
        type: type,
      );
    } catch (_) {
      return null;
    }
  }

  void _showImagePreview(String url) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.85),
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              final squareSide =
                  (size.width < size.height) ? size.width : size.height;

              return Center(
                child: SizedBox(
                  width: squareSide,
                  height: squareSide,
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.broken_image_outlined,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Text(
        message,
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
              'Failed to load talent',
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
              onPressed: _loadDetail,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaInfo {
  final String url;
  final String type;

  const _MediaInfo({
    required this.url,
    required this.type,
  });
}

class _VideoPreview extends StatefulWidget {
  final String url;

  const _VideoPreview({required this.url});

  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _hasError = false;
  String? _errorMsg;

  Future<void> _initController() async {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
        ..setLooping(true);

      await _controller!.initialize();

      _controller!.addListener(() {
        final c = _controller!;
        if (c.value.hasError) {
          if (mounted) setState(() {
            _hasError = true;
            _errorMsg = c.value.errorDescription;
          });
        }
      });

      if (mounted) setState(() => _initialized = true);
    } catch (e) {
      if (mounted) setState(() {
        _hasError = true;
        _errorMsg = e.toString();
      });
    }
  }

  Future<void> _retry() async {
    try {
      setState(() {
        _hasError = false;
        _errorMsg = null;
        _initialized = false;
      });
      await _controller?.dispose();
      _controller = null;
      await _initController();
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    _initController();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (_hasError) {
      return Container(
        height: 220,
        width: double.infinity,
        color: colors.surfaceVariant,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 36, color: colors.onSurface),
              const SizedBox(height: 8),
              Text('Preview unavailable', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              if (_errorMsg != null)
                Text(_errorMsg!, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: _retry, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (!_initialized || _controller == null) {
      return Container(
        height: 220,
        width: double.infinity,
        color: colors.surfaceVariant,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final controller = _controller!;

    return Stack(
      alignment: Alignment.center,
      children: [
        AspectRatio(
          aspectRatio: controller.value.aspectRatio,
          child: VideoPlayer(controller),
        ),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.surface.withOpacity(0.7),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              if (_hasError || !_initialized) return;
              setState(() {
                if (controller.value.isPlaying) {
                  controller.pause();
                } else {
                  controller.play();
                }
              });
            },
          ),
        ),
      ],
    );
  }
}
