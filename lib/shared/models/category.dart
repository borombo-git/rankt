import 'package:hive/hive.dart';

part 'category.g.dart';

/// Categories available for ranking queries.
@HiveType(typeId: 0)
enum RankCategory {
  @HiveField(0)
  books('📚', 'Books'),
  @HiveField(1)
  movies('🎬', 'Movies'),
  @HiveField(2)
  songs('🎵', 'Songs'),
  @HiveField(3)
  places('📍', 'Places'),
  @HiveField(4)
  games('🎮', 'Games'),
  @HiveField(5)
  restaurants('🍽️', 'Restaurants'),
  @HiveField(6)
  general('✨', 'General');

  final String emoji;
  final String displayName;

  const RankCategory(this.emoji, this.displayName);

  /// Formatted label for UI display (e.g. "📚 Books").
  String get label => '$emoji $displayName';
}
