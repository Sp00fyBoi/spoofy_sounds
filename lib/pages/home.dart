import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/theme/app_sizes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/sounds_manager.dart';
import '../widgets/custom_snackbar.dart';
import '../widgets/upload_sound_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SoundsManager _soundsManager = SoundsManager();
  List<SoundItem> _sounds = [];

  @override
  void initState() {
    super.initState();
    _loadSounds();
  }

  Future<void> _loadSounds() async {
    final sounds = await _soundsManager.getSounds();
    setState(() {
      _sounds = sounds;
    });
  }

  void _showUploadDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return UploadSoundDialog(
          onSoundAdded: (sound) async {
            await _soundsManager.addSound(sound);
            _showSnackBar('Sound "${sound.name}" uploaded', SnackBarType.success);
            _loadSounds();
          },
        );
      },
    );
  }

  void _showSnackBar(String message, SnackBarType type) {
    CustomSnackbar.instance.show(context, message, type);
  }

  void _playSound(String filePath) {
    _soundsManager.playSound(filePath);
  }

  @override
  Widget build(BuildContext context) {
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
            icon: const Icon(Icons.upload_file, color: AppTheme.primaryColor),
            onPressed: _showUploadDialog,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSize.defaultPadding),
        child: _sounds.isEmpty
            ? Center(
          child: Text(
            'No sounds uploaded yet.\nTap the upload button to add sounds.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.primaryColor, fontSize: 18),
          ),
        )
            : GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 150,
            mainAxisExtent: 100,
            crossAxisSpacing: AppSize.smallPadding,
            mainAxisSpacing: AppSize.smallPadding,
          ),
          itemCount: _sounds.length,
          itemBuilder: (context, index) {
            final sound = _sounds[index];
            return GestureDetector(
              onTap: () => _playSound(sound.filePath),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(AppSize.radiusM),
                ),
                child: Text(
                  sound.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
