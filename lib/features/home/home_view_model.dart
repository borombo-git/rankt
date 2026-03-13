import 'package:lazx/lazx.dart';
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/utils/logger.dart';

/// A pre-built suggestion that populates the prompt builder fields.
class SuggestedQuery {
  final String label;
  final RankCategory category;
  final int count;
  final String criteria;

  const SuggestedQuery({
    required this.label,
    required this.category,
    required this.count,
    required this.criteria,
  });
}

class HomeViewModel extends LazxViewModel {
  final selectedCategory = LazxData<RankCategory>(RankCategory.general);
  final selectedCount = LazxData<int>(10);
  final criteria = LazxData<String>('');
  final freeformQuery = LazxData<String>('');

  @override
  List<LazxDisposable> get props => [
        selectedCategory,
        selectedCount,
        criteria,
        freeformQuery,
      ];

  static const suggestedQueries = [
    SuggestedQuery(
      label: 'Top 10 Sci-Fi',
      category: RankCategory.books,
      count: 10,
      criteria: 'Focus on modern classics from the last 30 years',
    ),
    SuggestedQuery(
      label: 'Best Coffee in Paris',
      category: RankCategory.restaurants,
      count: 10,
      criteria: 'Specialty coffee shops with great ambiance',
    ),
    SuggestedQuery(
      label: 'Top 10 Thriller Movies',
      category: RankCategory.movies,
      count: 10,
      criteria: 'Psychological thrillers with plot twists',
    ),
    SuggestedQuery(
      label: '15 Chill Study Songs',
      category: RankCategory.songs,
      count: 15,
      criteria: 'Lo-fi, ambient, or instrumental tracks',
    ),
    SuggestedQuery(
      label: '5 Cozy Indie Games',
      category: RankCategory.games,
      count: 5,
      criteria: 'Relaxing gameplay, pixel art or hand-drawn style',
    ),
    SuggestedQuery(
      label: 'Hidden Gem Cities',
      category: RankCategory.places,
      count: 10,
      criteria: 'Underrated European destinations for solo travelers',
    ),
  ];

  /// Populates the prompt builder from a suggestion chip tap.
  void selectSuggestion(SuggestedQuery suggestion) {
    AppLogger.home.info('Suggestion tapped: ${suggestion.label}');
    selectedCategory.push(suggestion.category);
    selectedCount.push(suggestion.count);
    criteria.push(suggestion.criteria);
  }

  /// Triggered by the "Generate" button — log only for now.
  void onGenerate() {
    final cat = selectedCategory.value;
    final count = selectedCount.value;
    final crit = criteria.value;
    AppLogger.home.info(
      'Generate tapped — $count ${cat.displayName}, criteria: "$crit"',
    );
  }

  /// Triggered by the freeform send button — log only for now.
  void onFreeformSend() {
    final query = freeformQuery.value;
    AppLogger.home.info('Freeform send — query: "$query"');
  }
}
