import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../../config/app_config.dart';
import '../../config/app_theme.dart';
import '../../models/user_models.dart';
import '../../services/api_service.dart';

class TalentPortfolioScreen extends StatefulWidget {
  const TalentPortfolioScreen({super.key});

  @override
  State<TalentPortfolioScreen> createState() => _TalentPortfolioScreenState();
}

class _TalentPortfolioScreenState extends State<TalentPortfolioScreen> {
  final ApiService _apiService = ApiService();
  final List<PortfolioItem> _portfolioItems = [];
  bool _isLoading = false;
  String? _errorMessage;
  final Map<int, Future<_MediaInfo?>> _mediaInfoFutures = {};

  @override
  void initState() {
    super.initState();
    _loadPortfolio();
  }

  Future<void> _loadPortfolio() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = await _apiService.getOwnPortfolio();
      if (!mounted) return;
      setState(() {
        _portfolioItems
          ..clear()
          ..addAll(items);
        _portfolioItems.sort((a, b) => b.id.compareTo(a.id));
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

  String _resolveMediaUrl(String url) {
    if (url.isEmpty) {
      return '';
    }

    return url.startsWith('http') ? url : '${AppConfig.baseUrl}$url';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Builder(builder: (context) {
          if (_isLoading) return const Center(child: CircularProgressIndicator());
          if (_errorMessage != null) return _buildErrorState();
          if (_portfolioItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Text(
                    'No Portfolio Items',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing8),
                  Text(
                    'Add your first portfolio item',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  ElevatedButton(
                    onPressed: () => _showPortfolioForm(),
                    child: const Text('Add Portfolio Item'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadPortfolio,
            child: ListView.builder(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              itemCount: _portfolioItems.length,
              itemBuilder: (context, index) {
                final item = _portfolioItems[index];
                return _buildFeedCard(item);
              },
            ),
          );
        }),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPortfolioForm(),
        child: const Icon(Icons.add),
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
              'Failed to load portfolio',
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
              onPressed: _loadPortfolio,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPortfolioForm({PortfolioItem? item}) async {
    final titleController =
        TextEditingController(text: item != null ? item.title : '');
    final descriptionController =
        TextEditingController(text: item?.description ?? '');
    final roleController = TextEditingController(text: item?.role ?? '');
    bool countAsExperience = item?.countAsExperience ?? false;
    XFile? selectedMedia;
    bool isUploading = false;

    final picker = ImagePicker();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title:
              Text(item == null ? 'Add Portfolio Item' : 'Edit Portfolio Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(hintText: 'Title'),
                ),
                const SizedBox(height: AppTheme.spacing12),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Description'),
                ),
                const SizedBox(height: AppTheme.spacing12),
                TextField(
                  controller: roleController,
                  decoration: const InputDecoration(hintText: 'Role (optional)'),
                ),
                const SizedBox(height: AppTheme.spacing12),
                SwitchListTile.adaptive(
                  value: countAsExperience,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Count as experience'),
                  onChanged: (value) {
                    setDialogState(() => countAsExperience = value);
                  },
                ),
                const SizedBox(height: AppTheme.spacing12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          if (isUploading) return;
                          final file = await picker.pickImage(
                            source: ImageSource.gallery,
                          );
                          if (file == null) return;
                          setDialogState(() => selectedMedia = file);
                        },
                        icon: const Icon(Icons.image_outlined),
                        label: const Text('Image'),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacing12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          if (isUploading) return;
                          final file = await picker.pickVideo(
                            source: ImageSource.gallery,
                          );
                          if (file == null) return;
                          setDialogState(() => selectedMedia = file);
                        },
                        icon: const Icon(Icons.videocam_outlined),
                        label: const Text('Video'),
                      ),
                    ),
                  ],
                ),
                if (selectedMedia != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppTheme.spacing8),
                    child: Row(
                      children: [
                        const Icon(Icons.attach_file, size: 16),
                        const SizedBox(width: AppTheme.spacing8),
                        Expanded(
                          child: Text(
                            selectedMedia!.name,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (isUploading) return;
                Navigator.of(context).pop(true);
              },
              child: Text(item == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );

    if (result != true) return;

    final title = titleController.text.trim();
    if (title.isEmpty) {
      _showSnack('Title is required');
      return;
    }

    try {
      int? mediaId = item?.mediaId;
      if (selectedMedia != null) {
        mediaId = await _apiService.uploadMediaFile(selectedMedia!);
      }

      final desc = descriptionController.text.trim();
      final roleText = roleController.text.trim();

      if (item == null) {
        await _apiService.createPortfolioItem(
          title: title,
          description: desc.isEmpty ? null : desc,
          role: roleText.isEmpty ? null : roleText,
          countAsExperience: countAsExperience,
          mediaId: mediaId,
        );
      } else {
        await _apiService.updatePortfolioItem(
          id: item.id,
          title: title,
          description: desc.isEmpty ? null : desc,
          role: roleText.isEmpty ? null : roleText,
          countAsExperience: countAsExperience,
          mediaId: mediaId,
        );
      }

      if (!mounted) return;
      await _loadPortfolio();
    } catch (e) {
      _showSnack('Failed to save item: $e');
    }
  }

  Widget _buildFeedCard(PortfolioItem item) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacing16),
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
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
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
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: colors.onBackground,
                        ),
                      ),
                      if (item.role != null && item.role!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppTheme.spacing4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.spacing8,
                              vertical: AppTheme.spacing4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.secondary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusSmall,
                              ),
                            ),
                            child: Text(
                              item.role!,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: colors.secondary),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showPortfolioForm(item: item);
                    } else if (value == 'delete') {
                      _confirmDelete(item);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _buildMediaPreview(item),
          if (item.description != null && item.description!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              child: Text(
                item.description!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                ),
              ),
            ),
          if (item.countAsExperience == true)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacing16,
                vertical: AppTheme.spacing8,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: colors.primary,
                  ),
                  const SizedBox(width: AppTheme.spacing8),
                  Text(
                    'Counts as experience',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppTheme.spacing8),
        ],
      ),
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

    // If mediaUrl is available from backend, use it directly
    if (item.mediaUrl != null && item.mediaUrl!.isNotEmpty) {
      final fullUrl = _resolveMediaUrl(item.mediaUrl!);
      
      if (item.mediaType != null && item.mediaType!.toLowerCase().startsWith('video')) {
        return _VideoPreview(url: fullUrl);
      }

      return GestureDetector(
        onTap: () => _showImagePreview(fullUrl),
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: Image.network(
            fullUrl,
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
    }

    // Otherwise, fetch media info via API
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
      final path = data['url'] as String?;
      final type = data['type'] as String? ?? '';
      if (path == null) return null;
      return _MediaInfo(
        url: '${AppConfig.baseUrl}$path',
        type: type,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _confirmDelete(PortfolioItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Portfolio Item'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _apiService.deletePortfolioItem(item.id);
      if (!mounted) return;
      await _loadPortfolio();
    } catch (e) {
      _showSnack('Failed to delete item: $e');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
              final squareSide = (size.width < size.height)
                  ? size.width
                  : size.height;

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
            icon: Icon(
              controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
            ),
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
