import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/constants.dart';
import '../domain/providers/sound_provider.dart';
import '../widgets/custom_snackbar.dart';
import '../widgets/discord_mode_toggle.dart';
import '../widgets/upload_sound_dialog.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Track which expansion tiles are expanded
  final Map<String, bool> _expandedCategories = {};

  @override
  Widget build(BuildContext context) {
    final soundsAsync = ref.watch(soundsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: AppTheme.blackColor,
      appBar: AppBar(
        title: const Text(
          'Sound Board',
          style: TextStyle(color: AppTheme.primaryColor),
        ),
        backgroundColor: AppTheme.darkPrimaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppTheme.primaryColor),
            tooltip: 'Settings',
            onPressed: () {
              // Your settings navigation
            },
          ),
          IconButton(
            icon: const Icon(Icons.upload_file, color: AppTheme.primaryColor),
            tooltip: 'Upload Sounds',
            onPressed: _showUploadDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // NEW: Discord Mode Toggle
          const DiscordModeToggle(),
          Expanded(
            child: soundsAsync.when(
              data: (allSounds) {
                if (allSounds.isEmpty) {
                  return const Center(
                    child: Text(
                      'No sounds uploaded yet.\nClick the upload button to add sounds.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 18,
                      ),
                    ),
                  );
                }

                // Group sounds by category
                final Map<String, List<dynamic>> soundsByCategory = {};
                for (final sound in allSounds) {
                  final category = sound.category ?? 'Uncategorized';
                  soundsByCategory.putIfAbsent(category, () => []);
                  soundsByCategory[category]!.add(sound);
                }

                // Get favorites
                final favorites = allSounds.where((s) => s.isFavorite).toList();

                // Sort categories alphabetically
                final sortedCategories = soundsByCategory.keys.toList()..sort();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Favorites Section (always first)
                    if (favorites.isNotEmpty)
                      _buildCategoryExpansionTile(
                        categoryName: 'Favorites',
                        sounds: favorites,
                        icon: Icons.star,
                        categoryColor: Colors.amber,
                      ),

                    // Category Sections
                    ...sortedCategories.map((category) {
                      return _buildCategoryExpansionTile(
                        categoryName: category,
                        sounds: soundsByCategory[category]!,
                        icon: _getCategoryIcon(category),
                        categoryColor: _getCategoryColor(category),
                      );
                    }),
                  ],
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppTheme.primaryColor,
                ),
              ),
              error: (err, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error: $err',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(soundsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryExpansionTile({
    required String categoryName,
    required List<dynamic> sounds,
    required IconData icon,
    required Color categoryColor,
  }) {
    // Initialize expansion state if not exists
    _expandedCategories.putIfAbsent(categoryName, () => true);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.darkPrimaryColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: categoryColor.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: _expandedCategories[categoryName] ?? true,
            onExpansionChanged: (expanded) {
              setState(() {
                _expandedCategories[categoryName] = expanded;
              });
            },
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: categoryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: categoryColor,
                size: 24,
              ),
            ),
            title: Text(
              categoryName,
              style: const TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              '${sounds.length} sound${sounds.length != 1 ? 's' : ''}',
              style: TextStyle(
                color: AppTheme.primaryColor.withOpacity(0.7),
                fontSize: 13,
              ),
            ),
            iconColor: categoryColor,
            collapsedIconColor: categoryColor,
            backgroundColor: Colors.transparent,
            collapsedBackgroundColor: Colors.transparent,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 150,
                    mainAxisExtent: 100,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: sounds.length,
                  itemBuilder: (ctx, i) => _buildSoundTile(sounds[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSoundTile(sound) {
    return InkWell(
      onTap: () => _playSound(sound.id),
      onLongPress: () => _showOptions(sound.id),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: _getCategoryColor(sound.category),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.music_note,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      sound.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (sound.playCount > 0)
                    Text(
                      '${sound.playCount} plays',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                      ),
                    ),
                ],
              ),
            ),
            if (sound.isFavorite)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 14,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String? category) {
    const map = {
      'Music': Color(0xFF9C27B0), // Purple
      'Effects': Color(0xFF2196F3), // Blue
      'Voice': Color(0xFF4CAF50), // Green
      'Notifications': Color(0xFFFF9800), // Orange
      'Uncategorized': AppTheme.primaryColor,
    };
    return map[category ?? 'Uncategorized'] ?? AppTheme.primaryColor;
  }

  IconData _getCategoryIcon(String category) {
    const iconMap = {
      'Music': Icons.music_note,
      'Effects': Icons.auto_awesome,
      'Voice': Icons.record_voice_over,
      'Notifications': Icons.notifications,
      'Uncategorized': Icons.category,
    };
    return iconMap[category] ?? Icons.category;
  }

  void _showUploadDialog() {
    showDialog(
      context: context,
      builder: (_) => UploadSoundDialog(
        onSoundsAdded: () {
          ref.invalidate(soundsProvider);
          CustomSnackbar.instance.show(
            context,
            'Sounds uploaded successfully!',
            SnackBarType.success,
          );
        },
      ),
    );
  }

  Future<void> _playSound(String id) async {
    try {
      await ref.read(soundsProvider.notifier).playSound(id);
    } catch (e) {
      CustomSnackbar.instance.show(
        context,
        'Failed to play sound',
        SnackBarType.error,
      );
    }
  }

  void _showOptions(String id) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkPrimaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.star, color: AppTheme.primaryColor),
              title: const Text(
                'Toggle Favorite',
                style: TextStyle(color: AppTheme.primaryColor),
              ),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(soundsProvider.notifier).toggleFavorite(id);
                CustomSnackbar.instance.show(
                  context,
                  'Favorite updated',
                  SnackBarType.success,
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () async {
                Navigator.pop(context);
                final confirm = await _showDeleteConfirmation();
                if (confirm == true && mounted) {
                  await ref.read(soundsProvider.notifier).deleteSound(id);
                  CustomSnackbar.instance.show(
                    context,
                    'Sound deleted',
                    SnackBarType.success,
                  );
                }
              },
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showDeleteConfirmation() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkPrimaryColor,
        title: const Text(
          'Delete Sound',
          style: TextStyle(color: AppTheme.primaryColor),
        ),
        content: const Text(
          'Are you sure you want to delete this sound?',
          style: TextStyle(color: AppTheme.primaryColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
