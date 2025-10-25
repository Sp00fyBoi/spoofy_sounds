import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'sound_model.g.dart';

@HiveType(typeId: 0)
class SoundModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String filePath;

  @HiveField(3)
  String category;

  @HiveField(4)
  int order;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime? lastPlayedAt;

  @HiveField(7)
  int playCount;

  @HiveField(8)
  bool isFavorite;

  @HiveField(9)
  double volume;

  SoundModel({
    String? id,
    required this.name,
    required this.filePath,
    this.category = 'Uncategorized',
    this.order = 0,
    DateTime? createdAt,
    this.lastPlayedAt,
    this.playCount = 0,
    this.isFavorite = false,
    this.volume = 1.0,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  SoundModel copyWith({
    String? name,
    String? filePath,
    String? category,
    int? order,
    DateTime? lastPlayedAt,
    int? playCount,
    bool? isFavorite,
    double? volume,
  }) {
    return SoundModel(
      id: id,
      name: name ?? this.name,
      filePath: filePath ?? this.filePath,
      category: category ?? this.category,
      order: order ?? this.order,
      createdAt: createdAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      playCount: playCount ?? this.playCount,
      isFavorite: isFavorite ?? this.isFavorite,
      volume: volume ?? this.volume,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'filePath': filePath,
    'category': category,
    'order': order,
    'createdAt': createdAt.toIso8601String(),
    'lastPlayedAt': lastPlayedAt?.toIso8601String(),
    'playCount': playCount,
    'isFavorite': isFavorite,
    'volume': volume,
  };

  factory SoundModel.fromJson(Map<String, dynamic> json) {
    return SoundModel(
      id: json['id'],
      name: json['name'],
      filePath: json['filePath'],
      category: json['category'] ?? 'Uncategorized',
      order: json['order'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      lastPlayedAt: json['lastPlayedAt'] != null
          ? DateTime.parse(json['lastPlayedAt'])
          : null,
      playCount: json['playCount'] ?? 0,
      isFavorite: json['isFavorite'] ?? false,
      volume: json['volume']?.toDouble() ?? 1.0,
    );
  }
}
