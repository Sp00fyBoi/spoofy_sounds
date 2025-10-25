import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/file_manager.dart';
import '../../data/datasources/sound_local_datasource.dart';
import '../../data/models/sound_model.dart';
import '../../data/repositories/sound_repository.dart';

// Simple providers
final fileManagerProvider = Provider<FileManager>((ref) => FileManager());

final soundLocalDataSourceProvider = Provider<SoundLocalDataSource>(
      (ref) => SoundLocalDataSource(),
);

final soundRepositoryProvider = Provider<SoundRepository>((ref) {
  return SoundRepository(
    localDataSource: ref.read(soundLocalDataSourceProvider),
    fileManager: ref.read(fileManagerProvider),
  );
});

// Main sounds state provider
class SoundsNotifier extends AsyncNotifier<List<SoundModel>> {
  @override
  Future<List<SoundModel>> build() async {
    final repo = ref.read(soundRepositoryProvider);
    await repo.init();
    return await repo.getAllSounds();
  }

  Future<void> addSound(String name, String path, String category) async {
    final repo = ref.read(soundRepositoryProvider);
    await repo.addSound(name: name, originalFilePath: path, category: category);
    ref.invalidateSelf();
  }

  Future<void> addMultipleSounds(
      List<String> paths,
      List<String> names,
      String category,
      ) async {
    final repo = ref.read(soundRepositoryProvider);
    await repo.addMultipleSounds(
      originalFilePaths: paths,
      names: names,
      category: category,
    );
    ref.invalidateSelf();
  }

  Future<void> deleteSound(String id) async {
    final repo = ref.read(soundRepositoryProvider);
    await repo.deleteSound(id);
    ref.invalidateSelf();
  }

  Future<void> playSound(String id) async {
    final repo = ref.read(soundRepositoryProvider);
    await repo.playSound(id);
    ref.invalidateSelf();
  }

  Future<void> toggleFavorite(String id) async {
    final repo = ref.read(soundRepositoryProvider);
    await repo.toggleFavorite(id);
    ref.invalidateSelf();
  }

  Future<void> reorderSounds(List<String> ids) async {
    final repo = ref.read(soundRepositoryProvider);
    await repo.reorderSounds(ids);
    ref.invalidateSelf();
  }
}

final soundsProvider = AsyncNotifierProvider<SoundsNotifier, List<SoundModel>>(
  SoundsNotifier.new,
);

// Categories provider
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.read(soundRepositoryProvider);
  return await repo.getAllCategories();
});
