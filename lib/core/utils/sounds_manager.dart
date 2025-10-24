
import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundItem {
  final String name;
  final String filePath;

  SoundItem({required this.name, required this.filePath});

  Map<String, dynamic> toJson() => {
    'name': name,
    'filePath': filePath,
  };

  static SoundItem fromJson(Map<String, dynamic> json) {
    return SoundItem(name: json['name'], filePath: json['filePath']);
  }
}

class SoundsManager {
  static const _storageKey = 'saved_sounds';
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<List<SoundItem>> getSounds() async {
    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList(_storageKey) ?? [];
    return savedList
        .map((e) => SoundItem.fromJson(jsonDecode(e)))
        .toList();
  }

  Future<void> addSound(SoundItem sound) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_storageKey) ?? [];
    list.add(jsonEncode(sound.toJson()));
    await prefs.setStringList(_storageKey, list);
  }

  Future<void> playSound(String filePath) async {
    await _audioPlayer.play(DeviceFileSource(filePath));
  }
}
