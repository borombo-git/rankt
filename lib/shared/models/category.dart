/// Categories available for ranking queries.
enum RankCategory {
  books('📚', 'Books'),
  movies('🎬', 'Movies'),
  songs('🎵', 'Songs'),
  places('📍', 'Places'),
  games('🎮', 'Games'),
  restaurants('🍽️', 'Restaurants'),
  general('✨', 'General');

  final String emoji;
  final String displayName;

  const RankCategory(this.emoji, this.displayName);

  /// Formatted label for UI display (e.g. "📚 Books").
  String get label => '$emoji $displayName';
}
