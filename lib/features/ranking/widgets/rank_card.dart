import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/models/rank_item.dart';
import 'package:rankt/shared/theme/app_theme.dart';

class RankCard extends StatelessWidget {
  final RankItem item;
  final RankCategory category;
  final VoidCallback? onTap;

  const RankCard({super.key, required this.item, required this.category, this.onTap});

  bool get _isTop3 => item.rank <= 3;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.mdBorder,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdBorder,
          child: ClipRRect(
            borderRadius: AppRadius.mdBorder,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Gold bar for top 3
                  if (_isTop3)
                    Container(width: 5, color: AppColors.accent),

                  // Content
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          _buildRankNumber(),
                          const SizedBox(width: AppSpacing.md),
                          _buildImage(),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: _buildTextColumn()),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRankNumber() {
    return Text(
      '#${item.rank}',
      style: AppTypography.custom(
        size: 28,
        weight: FontWeight.w900,
        color: _isTop3 ? AppColors.accent : AppColors.textSecondary,
      ).copyWith(
        shadows: [
          Shadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (item.imageUrl != null) {
      return ClipRRect(
        borderRadius: AppRadius.smBorder,
        child: CachedNetworkImage(
          imageUrl: item.imageUrl!,
          width: 72,
          height: 72,
          fit: BoxFit.cover,
          placeholder: (_, __) => _buildImageFallback(),
          errorWidget: (_, __, ___) => _buildImageFallback(),
        ),
      );
    }
    return _buildImageFallback();
  }

  Widget _buildImageFallback() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        borderRadius: AppRadius.smBorder,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceLight,
            AppColors.primary.withValues(alpha: 0.1),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        category.emoji,
        style: const TextStyle(fontSize: 28),
      ),
    );
  }

  Widget _buildTextColumn() {
    final metadataValue = _primaryMetadata;
    final hasRating = item.rating != null;
    final hasMetadata = metadataValue != null;
    final showMetadataRow = hasRating || hasMetadata;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Title
        Text(
          item.name,
          style: AppTypography.custom(
            size: 15,
            weight: FontWeight.w700,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xs),

        // Description
        Text(
          item.description,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        // Metadata row
        if (showMetadataRow) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              if (hasRating) ...[
                Icon(Icons.star_rounded, size: 14, color: AppColors.accent),
                const SizedBox(width: 2),
                Text(
                  item.rating!.toStringAsFixed(1),
                  style: AppTypography.custom(
                    size: 12,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
              if (hasRating && hasMetadata)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Text(
                    '\u2022',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              if (hasMetadata)
                Flexible(
                  child: Text(
                    metadataValue,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  /// Picks the most relevant metadata value based on category.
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
}
