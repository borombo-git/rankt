import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/models/rank_item.dart';
import 'package:rankt/shared/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class ItemDetailBottomSheet extends StatelessWidget {
  final RankItem item;
  final RankCategory category;

  const ItemDetailBottomSheet({
    super.key,
    required this.item,
    required this.category,
  });

  static Future<void> show(
    BuildContext context, {
    required RankItem item,
    required RankCategory category,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (_) => ItemDetailBottomSheet(item: item, category: category),
    );
  }

  bool get _isTop3 => item.rank <= 3;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderMuted,
                    borderRadius: AppRadius.fullBorder,
                  ),
                ),
              ),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildImageArea(context),
                      const SizedBox(height: AppSpacing.lg),
                      _buildTitleRow(),
                      _buildMetadataPills(),
                      _buildDescription(),
                      _buildSearchButton(),
                      SizedBox(
                        height:
                            MediaQuery.of(context).padding.bottom +
                            AppSpacing.lg,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageArea(BuildContext context) {
    final hasImage = item.imageUrl != null;
    final heroTag = 'item-image-${item.rank}-${item.name}';

    return ClipRRect(
      borderRadius: AppRadius.lgBorder,
      child: Stack(
        children: [
          if (hasImage)
            GestureDetector(
              onTap: () => _openFullScreenImage(context, heroTag),
              child: Hero(
                tag: heroTag,
                child: CachedNetworkImage(
                  imageUrl: item.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => _buildImagePlaceholder(),
                  errorWidget: (_, __, ___) => _buildImagePlaceholder(),
                ),
              ),
            )
          else
            _buildImagePlaceholder(),
          Positioned(
            left: AppSpacing.md,
            bottom: AppSpacing.md,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: _isTop3 ? AppColors.accent : AppColors.primary,
                borderRadius: AppRadius.fullBorder,
              ),
              child: Text(
                '#${item.rank}',
                style: AppTypography.custom(
                  size: 18,
                  weight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openFullScreenImage(BuildContext context, String heroTag) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.85),
        pageBuilder: (_, __, ___) => _FullScreenImage(
          imageUrl: item.imageUrl!,
          heroTag: heroTag,
        ),
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surfaceLight,
            AppColors.primary.withValues(alpha: 0.15),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        category.emoji,
        style: const TextStyle(fontSize: 48),
      ),
    );
  }

  Widget _buildTitleRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(item.name, style: AppTypography.h2)),
        const SizedBox(width: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: AppRadius.fullBorder,
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(category.emoji, style: const TextStyle(fontSize: 14)),
              const SizedBox(width: AppSpacing.xs),
              Text(
                category.displayName.toUpperCase(),
                style: AppTypography.custom(
                  size: 11,
                  weight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataPills() {
    final pills = <Widget>[];

    // Rating pill
    if (item.rating != null) {
      pills.add(
        _MetadataPill(
          icon: Icon(Icons.star_rounded, size: 14, color: AppColors.accent),
          value: item.rating!.toStringAsFixed(1),
        ),
      );
    }

    // Metadata pills
    for (final entry in item.metadata.entries) {
      pills.add(
        _MetadataPill(
          icon: Icon(
            _iconForKey(entry.key),
            size: 14,
            color: AppColors.textSecondary,
          ),
          value: entry.value,
        ),
      );
    }

    if (pills.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: pills,
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'THE RANKT TAKE',
            style: AppTypography.custom(
              size: 12,
              weight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.description,
            style: AppTypography.body.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchButton() {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () {
            launchUrl(
              Uri.https('www.google.com', '/search', {'q': item.name}),
              mode: LaunchMode.externalApplication,
            );
          },
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.fullBorder),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Search on Google',
                style: AppTypography.custom(
                  size: 14,
                  weight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForKey(String key) {
    switch (key.toLowerCase()) {
      case 'year':
        return Icons.calendar_today_rounded;
      case 'author':
      case 'director':
      case 'artist':
        return Icons.person_rounded;
      case 'genre':
        return Icons.category_rounded;
      case 'country':
        return Icons.public_rounded;
      case 'language':
        return Icons.translate_rounded;
      case 'platform':
        return Icons.devices_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }
}

class _FullScreenImage extends StatelessWidget {
  final String imageUrl;
  final String heroTag;

  const _FullScreenImage({required this.imageUrl, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Hero(
            tag: heroTag,
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetadataPill extends StatelessWidget {
  final Widget icon;
  final String value;

  const _MetadataPill({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.smBorder,
        border: Border.all(color: AppColors.borderMuted),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: AppSpacing.xs),
          Text(
            value,
            style: AppTypography.custom(
              size: 12,
              weight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
