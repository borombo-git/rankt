import 'package:flutter/material.dart';
import 'package:rankt/app.dart';
import 'package:rankt/features/history/widgets/history_ranking_card.dart';
import 'package:rankt/features/history/widgets/undo_snack_bar.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/theme/app_theme.dart';

/// Wraps [HistoryRankingCard] with swipe-to-delete and undo SnackBar.
class DismissibleRankingCard extends StatelessWidget {
  final Ranking ranking;
  final VoidCallback? onTap;

  const DismissibleRankingCard({
    super.key,
    required this.ranking,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(ranking.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: AppRadius.mdBorder,
        ),
        child: const Icon(
          Icons.delete_rounded,
          color: Colors.white,
        ),
      ),
      onDismissed: (_) {
        // Capture messenger eagerly — context may become unmounted
        // after deletion triggers a rebuild (e.g. last item deleted).
        final messenger = ScaffoldMessenger.of(context);
        historyManager.deleteRanking(ranking.id);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: UndoSnackBarContent(
                onUndo: () {
                  messenger.hideCurrentSnackBar();
                  historyManager.saveRanking(ranking);
                },
              ),
              padding: EdgeInsets.zero,
              backgroundColor: AppColors.primaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.mdBorder,
              ),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              duration: const Duration(seconds: 4),
            ),
          );
      },
      child: HistoryRankingCard(
        ranking: ranking,
        onTap: onTap,
      ),
    );
  }
}
