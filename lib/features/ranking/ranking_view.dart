import 'package:flutter/material.dart';
import 'package:lazx/lazx.dart';
import 'package:rankt/features/ranking/ranking_view_model.dart';
import 'package:rankt/features/ranking/widgets/item_detail_bottom_sheet.dart';
import 'package:rankt/features/ranking/widgets/rank_card.dart';
import 'package:rankt/features/ranking/widgets/ranking_top_bar.dart';
import 'package:rankt/features/ranking/widgets/share_ranking_sheet.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/theme/app_theme.dart';
import 'package:rankt/shared/widgets/slide_in.dart';

class RankingView extends LazxView<RankingViewModel> {
  final Ranking ranking;

  RankingView({required this.ranking});

  @override
  RankingViewModel getViewModel() => RankingViewModel(ranking);

  @override
  Widget build(BuildContext context, RankingViewModel viewModel) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            RankingTopBar(
              onBack: () => Navigator.pop(context),
              onShare: () {
                final ranking = viewModel.currentRanking.value;
                if (ranking == null) return;
                ShareRankingSheet.show(context, ranking: ranking);
              },
            ),
            Expanded(
              child: LazxBuilder<Ranking?>(
                data: viewModel.currentRanking,
                builder: (context, ranking) {
                  if (ranking == null) return const SizedBox.shrink();

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category tag
                        SlideIn(
                          direction: SlideDirection.up,
                          child: _CategoryTag(
                            categoryName: ranking.category.displayName,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Title
                        SlideIn(
                          direction: SlideDirection.up,
                          delay: const Duration(milliseconds: 100),
                          child: _RankingTitle(title: ranking.title),
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        // Ranked items
                        ...List.generate(ranking.items.length, (i) {
                          final item = ranking.items[i];
                          return Padding(
                            key: ValueKey(item.rank),
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.md),
                            child: SlideIn(
                              direction: SlideDirection.right,
                              delay: Duration(milliseconds: 200 + i * 80),
                              hapticOnComplete: true,
                              child: RankCard(
                                item: item,
                                category: ranking.category,
                                onTap: () => ItemDetailBottomSheet.show(
                                  context,
                                  item: item,
                                  category: ranking.category,
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pill showing the category with a sparkle icon.
class _CategoryTag extends StatelessWidget {
  final String categoryName;

  const _CategoryTag({required this.categoryName});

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
          Text(
            '\u2728',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            categoryName.toUpperCase(),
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

/// Title with ~60% black / rest purple split for longer titles.
class _RankingTitle extends StatelessWidget {
  final String title;

  const _RankingTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final words = title.split(' ');

    // Skip split for short titles
    if (words.length <= 3) {
      return Text(title, style: AppTypography.h1);
    }

    final splitIndex = (words.length * 0.6).ceil();
    final blackPart = words.sublist(0, splitIndex).join(' ');
    final purplePart = ' ${words.sublist(splitIndex).join(' ')}';

    return RichText(
      text: TextSpan(
        style: AppTypography.h1,
        children: [
          TextSpan(text: blackPart),
          TextSpan(
            text: purplePart,
            style: AppTypography.h1.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
