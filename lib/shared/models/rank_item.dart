import 'package:hive/hive.dart';

part 'rank_item.g.dart';

/// A single ranked item within a [Ranking].
@HiveType(typeId: 1)
class RankItem extends HiveObject {
  @HiveField(0)
  final int rank;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final double? rating;

  @HiveField(4)
  final String? imageQuery;

  @HiveField(5)
  final String? imageUrl;

  @HiveField(6)
  final List<String> tags;

  @HiveField(7)
  final Map<String, String> metadata;

  RankItem({
    required this.rank,
    required this.name,
    required this.description,
    this.rating,
    this.imageQuery,
    this.imageUrl,
    this.tags = const [],
    this.metadata = const {},
  });

  RankItem copyWith({
    int? rank,
    String? name,
    String? description,
    double? rating,
    String? imageQuery,
    String? imageUrl,
    List<String>? tags,
    Map<String, String>? metadata,
  }) {
    return RankItem(
      rank: rank ?? this.rank,
      name: name ?? this.name,
      description: description ?? this.description,
      rating: rating ?? this.rating,
      imageQuery: imageQuery ?? this.imageQuery,
      imageUrl: imageUrl ?? this.imageUrl,
      tags: tags ?? this.tags,
      metadata: metadata ?? this.metadata,
    );
  }
}
