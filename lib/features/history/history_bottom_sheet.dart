import 'package:flutter/material.dart';
import 'package:lazx/lazx.dart';
import 'package:rankt/app.dart';
import 'package:rankt/features/history/widgets/dismissible_ranking_card.dart';
import 'package:rankt/features/history/widgets/history_empty_state.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/theme/app_theme.dart';

class HistoryBottomSheet extends StatelessWidget {
  const HistoryBottomSheet({super.key});

  /// Shows the history bottom sheet from the given [context].
  /// Returns the tapped [Ranking] or null if dismissed.
  static Future<Ranking?> show(BuildContext context) {
    return showModalBottomSheet<Ranking>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (_) => const HistoryBottomSheet(),
    );
  }

  void _showClearAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all rankings?'),
        content: const Text(
          'This will permanently delete all your saved rankings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              historyManager.clearAll();
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: Text(
              'Clear All',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          child: Scaffold(
            backgroundColor: Colors.white,
            body: Column(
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

                // Title row
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: LazxBuilder<List<Ranking>>(
                    data: historyManager.rankings,
                    builder: (context, rankings) {
                      final hasRankings =
                          rankings != null && rankings.isNotEmpty;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Your Rankings', style: AppTypography.h2),
                          if (hasRankings)
                            TextButton(
                              onPressed: () => _showClearAllDialog(context),
                              child: Text(
                                'Clear All',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),

                // Content
                Expanded(
                  child: LazxBuilder<List<Ranking>>(
                    data: historyManager.rankings,
                    builder: (context, rankings) {
                      if (rankings == null || rankings.isEmpty) {
                        return const HistoryEmptyState();
                      }
                      return ListView.separated(
                        controller: scrollController,
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          MediaQuery.of(context).padding.bottom + AppSpacing.lg,
                        ),
                        itemCount: rankings.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final ranking = rankings[index];
                          return DismissibleRankingCard(
                            ranking: ranking,
                            onTap: () => Navigator.pop(context, ranking),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
