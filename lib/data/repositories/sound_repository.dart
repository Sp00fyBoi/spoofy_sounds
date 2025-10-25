import 'package:audioplayers/audioplayers.dart';
import '../../core/utils/file_manager.dart';
import '../datasources/sound_local_datasource.dart';
import '../models/sound_model.dart';

class SoundRepository {
  final SoundLocalDataSource _localDataSource;
  final FileManager _fileManager;
  final AudioPlayer _audioPlayer = AudioPlayer();

  SoundRepository({
    required SoundLocalDataSource localDataSource,
    required FileManager fileManager,
  })  : _localDataSource = localDataSource,
        _fileManager = fileManager;

  Future<void> init() async {
    await _localDataSource.init();
  }

  Future<List<SoundModel>> getAllSounds() async {
    return _localDataSource.getAllSounds();
  }

  Future<SoundModel> addSound({
    required String name,
    required String originalFilePath,
    String category = 'Uncategorized',
  }) async {
    try {
      final newFilePath =
      await _fileManager.copyFileToAppDirectory(originalFilePath);

      final sounds = await getAllSounds();
      final nextOrder = sounds.isEmpty
          ? 0
          : sounds.map((s) => s.order).reduce((a, b) => a > b ? a : b) + 1;

      final sound = SoundModel(
        name: name,
        filePath: newFilePath,
        category: category,
        order: nextOrder,
      );

      await _localDataSource.addSound(sound);
      return sound;
    } catch (e) {
      throw Exception('Failed to add sound: $e');
    }
  }

  Future<List<SoundModel>> addMultipleSounds({
    required List<String> originalFilePaths,
    required List<String> names,
    String category = 'Uncategorized',
  }) async {
    try {
      if (originalFilePaths.length != names.length) {
        throw Exception('File paths and names length mismatch');
      }

      final newFilePaths =
      await _fileManager.copyMultipleFiles(originalFilePaths);

      final sounds = await getAllSounds();
      int startOrder = sounds.isEmpty
          ? 0
          : sounds.map((s) => s.order).reduce((a, b) => a > b ? a : b) + 1;

      final List<SoundModel> newSounds = [];
      for (int i = 0; i < newFilePaths.length; i++) {
        final sound = SoundModel(
          name: names[i],
          filePath: newFilePaths[i],
          category: category,
          order: startOrder + i,
        );
        newSounds.add(sound);
      }

      await _localDataSource.addMultipleSounds(newSounds);
      return newSounds;
    } catch (e) {
      throw Exception('Failed to add multiple sounds: $e');
    }
  }

  Future<void> updateSound(SoundModel sound) async {
    await _localDataSource.updateSound(sound);
  }

  Future<void> deleteSound(String id) async {
    try {
      final sound = _localDataSource.getSoundById(id);
      if (sound != null) {
        await _fileManager.deleteFile(sound.filePath);
        await _localDataSource.deleteSound(id);
      }
    } catch (e) {
      throw Exception('Failed to delete sound: $e');
    }
  }

  Future<void> playSound(String id) async {
    try {
      final sound = _localDataSource.getSoundById(id);
      if (sound != null) {
        final exists = await _fileManager.fileExists(sound.filePath);
        if (!exists) {
          throw Exception('Sound file not found');
        }

        await _audioPlayer.play(DeviceFileSource(sound.filePath));
        await _audioPlayer.setVolume(sound.volume);
        await _localDataSource.incrementPlayCount(id);
      }
    } catch (e) {
      throw Exception('Failed to play sound: $e');
    }
  }

  Future<void> stopSound() async {
    await _audioPlayer.stop();
  }

  Future<List<SoundModel>> getSoundsByCategory(String category) async {
    return _localDataSource.getSoundsByCategory(category);
  }

  Future<List<String>> getAllCategories() async {
    return _localDataSource.getAllCategories();
  }

  Future<void> toggleFavorite(String id) async {
    final sound = _localDataSource.getSoundById(id);
    if (sound != null) {
      final updatedSound = sound.copyWith(isFavorite: !sound.isFavorite);
      await _localDataSource.updateSound(updatedSound);
    }
  }

  Future<void> reorderSounds(List<String> orderedIds) async {
    await _localDataSource.reorderSounds(orderedIds);
  }

  Future<List<SoundModel>> searchSounds(String query) async {
    return _localDataSource.searchSounds(query);
  }

  Future<void> cleanupOrphanedFiles() async {
    final sounds = await getAllSounds();
    final validPaths = sounds.map((s) => s.filePath).toList();
    await _fileManager.cleanupOrphanedFiles(validPaths);
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
