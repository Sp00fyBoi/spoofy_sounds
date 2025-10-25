import 'package:hive/hive.dart';
import '../models/sound_model.dart';

class SoundLocalDataSource {
  static const String _boxName = 'sounds_box';
  late Box<SoundModel> _box;

  Future<void> init() async {
    _box = await Hive.openBox<SoundModel>(_boxName);
  }

  List<SoundModel> getAllSounds() {
    return _box.values.toList()..sort((a, b) => a.order.compareTo(b.order));
  }

  SoundModel? getSoundById(String id) {
    try {
      return _box.values.firstWhere((sound) => sound.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addSound(SoundModel sound) async {
    await _box.put(sound.id, sound);
  }

  Future<void> addMultipleSounds(List<SoundModel> sounds) async {
    final Map<String, SoundModel> soundsMap = {
      for (var sound in sounds) sound.id: sound
    };
    await _box.putAll(soundsMap);
  }

  Future<void> updateSound(SoundModel sound) async {
    await _box.put(sound.id, sound);
  }

  Future<void> deleteSound(String id) async {
    await _box.delete(id);
  }

  Future<void> deleteAllSounds() async {
    await _box.clear();
  }

  List<SoundModel> getSoundsByCategory(String category) {
    return _box.values.where((sound) => sound.category == category).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  List<String> getAllCategories() {
    final categories = _box.values.map((sound) => sound.category).toSet();
    return categories.toList()..sort();
  }

  List<SoundModel> getFavoriteSounds() {
    return _box.values.where((sound) => sound.isFavorite).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  Future<void> incrementPlayCount(String id) async {
    final sound = getSoundById(id);
    if (sound != null) {
      final updatedSound = sound.copyWith(
        playCount: sound.playCount + 1,
        lastPlayedAt: DateTime.now(),
      );
      await updateSound(updatedSound);
    }
  }

  Future<void> reorderSounds(List<String> orderedIds) async {
    for (int i = 0; i < orderedIds.length; i++) {
      final sound = getSoundById(orderedIds[i]);
      if (sound != null) {
        final updatedSound = sound.copyWith(order: i);
        await updateSound(updatedSound);
      }
    }
  }

  List<SoundModel> searchSounds(String query) {
    return _box.values
        .where((sound) =>
        sound.name.toLowerCase().contains(query.toLowerCase()))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }
}
