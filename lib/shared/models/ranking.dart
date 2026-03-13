import 'package:hive/hive.dart';
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/models/rank_item.dart';

part 'ranking.g.dart';

/// A complete ranking result with title, items, and metadata.
@HiveType(typeId: 2)
class Ranking extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final RankCategory category;

  @HiveField(3)
  final List<RankItem> items;

  @HiveField(4)
  final String query;

  @HiveField(5)
  final DateTime date;

  Ranking({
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
