import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/models/rank_item.dart';

/// A complete ranking result with title, items, and metadata.
class Ranking {
  final String id;
  final String title;
  final RankCategory category;
  final List<RankItem> items;
  final String query;
  final DateTime date;

  const Ranking({
    required this.id,
    required this.title,
    required this.category,
    required this.items,
    required this.query,
    required this.date,
  });

  Ranking copyWith({
    String? id,
    String? title,
    RankCategory? category,
    List<RankItem>? items,
    String? query,
    DateTime? date,
  }) {
    return Ranking(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      items: items ?? this.items,
      query: query ?? this.query,
      date: date ?? this.date,
    );
  }
}
