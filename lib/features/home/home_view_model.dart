import 'package:lazx/lazx.dart';
import 'package:rankt/app.dart';
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/services/openai_service.dart';
import 'package:rankt/shared/utils/logger.dart';

/// Tracks which button triggered the current generation.
enum GenerationSource { none, builder, freeform }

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

class HomeViewModel extends LazxViewModel with LazxExecutor {
  final selectedCategory = LazxData<RankCategory>(RankCategory.general);
  final selectedCount = LazxData<int>(10);
  final criteria = LazxData<String>('');
  final freeformQuery = LazxData<String>('');
  final generationSource = LazxData<GenerationSource>(GenerationSource.none);
  final lastResult = LazxData<Ranking?>(null);

  @override
  List<LazxDisposable> get props => [
        selectedCategory,
        selectedCount,
        criteria,
        freeformQuery,
        generationSource,
        lastResult,
        ...executorProps,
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

  /// Triggered by the "Generate" button — calls OpenAI with builder fields.
  Future<void> onGenerate() async {
    final cat = selectedCategory.value;
    final count = selectedCount.value;
    final crit = criteria.value;
    AppLogger.home.info(
      'Generate tapped — $count ${cat.displayName}, criteria: "$crit"',
    );

    generationSource.push(GenerationSource.builder);
    final result = await execute(
      () => OpenAiService.instance.generateFromBuilder(cat, count, crit),
    );

    if (result != null) {
      historyManager.saveRanking(result);
      AppLogger.home.info('Result: "${result.title}" — ${result.items.length} items');
      criteria.push('');
      lastResult.push(result);
    }
    generationSource.push(GenerationSource.none);
  }

  /// Triggered by the freeform send button — calls OpenAI with raw query.
  Future<void> onFreeformSend() async {
    final query = freeformQuery.value;
    AppLogger.home.info('Freeform send — query: "$query"');

    generationSource.push(GenerationSource.freeform);
    final result = await execute(
      () => OpenAiService.instance.generateFromFreeform(query),
    );

    if (result != null) {
      historyManager.saveRanking(result);
      AppLogger.home.info('Result: "${result.title}" — ${result.items.length} items');
      freeformQuery.push('');
      lastResult.push(result);
    }
    generationSource.push(GenerationSource.none);
  }
}
