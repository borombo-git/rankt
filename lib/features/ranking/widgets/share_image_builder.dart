import 'package:flutter/material.dart';
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/models/rank_item.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/theme/app_theme.dart';

/// Composable widget that renders the 360×640 share image card.
/// Wrap in a RepaintBoundary with a GlobalKey for capture.
class ShareImageBuilder extends StatelessWidget {
  final Ranking ranking;

  const ShareImageBuilder({super.key, required this.ranking});

  @override
  Widget build(BuildContext context) {
    final items = ranking.items.take(5).toList();

    return SizedBox(
      width: 360,
      height: 640,
      child: Container(
        padding: const EdgeInsets.all(20),
        color: AppColors.primary,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo
                Text(
                  'RANKT 👑',
                  style: AppTypography.custom(
                    size: 22,
                    weight: FontWeight.w900,
                    color: AppColors.textPrimary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 16),

                // Category pill
                _CategoryPill(category: ranking.category),
                const SizedBox(height: 12),

                // Title with color split
                _ShareTitle(title: ranking.title),
                const SizedBox(height: 20),

                // Rank rows
                ...List.generate(items.length, (i) {
                  return _ShareRankRow(
                    item: items[i],
                    category: ranking.category,
                    isLast: i == items.length - 1,
                  );
                }),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final RankCategory category;

  const _CategoryPill({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: AppRadius.fullBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('\u2728', style: const TextStyle(fontSize: 14)),
          const SizedBox(width: AppSpacing.xs),
          Text(
            category.displayName.toUpperCase(),
            style: AppTypography.custom(
              size: 12,
              weight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareTitle extends StatelessWidget {
  final String title;

  const _ShareTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final words = title.split(' ');

    if (words.length <= 3) {
      return SizedBox(
        width: double.infinity,
        child: Text(
          title,
          style: AppTypography.custom(size: 22, weight: FontWeight.w800),
        ),
      );
    }

    final splitIndex = (words.length * 0.6).ceil();
    final blackPart = words.sublist(0, splitIndex).join(' ');
    final purplePart = ' ${words.sublist(splitIndex).join(' ')}';

    return SizedBox(
      width: double.infinity,
      child: RichText(
        text: TextSpan(
          style: AppTypography.custom(size: 22, weight: FontWeight.w800),
          children: [
            TextSpan(text: blackPart),
            TextSpan(
              text: purplePart,
              style: AppTypography.custom(
                size: 22,
                weight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareRankRow extends StatelessWidget {
  final RankItem item;
  final RankCategory category;
  final bool isLast;

  const _ShareRankRow({
    required this.item,
    required this.category,
    required this.isLast,
  });

  bool get _isTop3 => item.rank <= 3;

  String? get _primaryMetadata {
    final meta = item.metadata;
    if (meta.isEmpty) return null;

    switch (category) {
      case RankCategory.movies:
      case RankCategory.games:
      case RankCategory.songs:
        return meta['year'] ?? meta['author'] ?? meta.values.first;
      case RankCategory.books:
        return meta['year'] ?? meta['author'] ?? meta.values.first;
      case RankCategory.restaurants:
        return meta['cuisine'] ?? meta.values.first;
      case RankCategory.places:
        return meta['country'] ?? meta.values.first;
      case RankCategory.general:
        return meta.values.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final metadataValue = _primaryMetadata;
    final hasRating = item.rating != null;
    final hasMetadata = metadataValue != null;
    final metadataParts = <String>[];
    if (hasRating) metadataParts.add('★ ${item.rating!.toStringAsFixed(1)}');
    if (hasMetadata) metadataParts.add(metadataValue);

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Gold bar for top 3
              Container(
                width: 3,
                color: _isTop3 ? AppColors.accent : Colors.transparent,
              ),
              const SizedBox(width: 8),

              // Rank number
              Text(
                '#${item.rank}',
                style: AppTypography.custom(
                  size: 20,
                  weight: FontWeight.w900,
                  color: _isTop3 ? AppColors.accent : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 10),

              // Name + metadata
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.name,
                        style: AppTypography.custom(
                          size: 13,
                          weight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (metadataParts.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          metadataParts.join(' · '),
                          style: AppTypography.custom(
                            size: 10,
                            weight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Divider (except after last item)
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.borderLight,
          ),
      ],
    );
  }
}
