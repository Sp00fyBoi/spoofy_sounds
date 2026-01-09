import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateProvider;
import '../core/theme/app_theme.dart';
import '../core/utils/audio_router.dart';

final discordModeProvider = StateProvider<bool>((ref) => false);

class DiscordModeToggle extends ConsumerWidget {
  const DiscordModeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDiscordMode = ref.watch(discordModeProvider);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDiscordMode
            ? Colors.green.withOpacity(0.1)
            : AppTheme.darkPrimaryColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDiscordMode
              ? Colors.green
              : AppTheme.primaryColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDiscordMode
                  ? Colors.green.withOpacity(0.2)
                  : AppTheme.primaryColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isDiscordMode ? Icons.discord : Icons.headphones,
              color: isDiscordMode ? Colors.green : AppTheme.primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDiscordMode ? 'Discord Mode' : 'Normal Mode',
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isDiscordMode
                      ? 'Sounds play through Discord mic'
                      : 'Sounds play on your speakers',
                  style: TextStyle(
                    color: AppTheme.primaryColor.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isDiscordMode,
            onChanged: (value) => _toggleDiscordMode(context, ref, value),
            activeColor: Colors.green,
            inactiveThumbColor: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }

  Future<void> _toggleDiscordMode(
      BuildContext context,
      WidgetRef ref,
      bool enable,
      ) async {
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        ),
      );

      bool success;
      if (enable) {
        success = await AudioRouter.routeAppToCable();
      } else {
        success = await AudioRouter.restoreDefaultAudio();
      }

      // Close loading
      if (context.mounted) Navigator.pop(context);

      if (success) {
        // ✅ MODERN WAY: Update state directly
        ref.read(discordModeProvider.notifier).state = enable;

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                enable
                    ? '✅ Discord Mode ON - Sounds will play in voice chat'
                    : '✅ Normal Mode - Sounds play on speakers',
              ),
              backgroundColor: enable ? Colors.green : Colors.blue,
            ),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Failed to switch audio mode'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
