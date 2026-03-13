/// A single ranked item within a [Ranking].
class RankItem {
  final int rank;
  final String name;
  final String description;
  final double? rating;
  final String? imageQuery;
  final String? imageUrl;
  final List<String> tags;
  final Map<String, String> metadata;

  const RankItem({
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
