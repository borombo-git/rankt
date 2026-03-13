import 'package:flutter/material.dart';
import 'package:lazx/lazx.dart';
import 'package:rankt/app.dart';
import 'package:rankt/features/history/widgets/history_empty_state.dart';
import 'package:rankt/features/history/widgets/history_ranking_card.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/theme/app_theme.dart';

class HistoryBottomSheet extends StatelessWidget {
  const HistoryBottomSheet({super.key});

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
                    final hasRankings = rankings != null && rankings.isNotEmpty;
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

              // Content — reactive to history changes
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
                            historyManager.deleteRanking(ranking.id);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: _UndoSnackBarContent(
                                    onUndo: () {
                                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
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
                            onTap: () =>
                                Navigator.pop(context, ranking),
                          ),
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

class _UndoSnackBarContent extends StatefulWidget {
  final VoidCallback onUndo;

  const _UndoSnackBarContent({required this.onUndo});

  @override
  State<_UndoSnackBarContent> createState() => _UndoSnackBarContentState();
}

class _UndoSnackBarContentState extends State<_UndoSnackBarContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Ranking deleted',
                  style: AppTypography.custom(
                    size: 14,
                    weight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              TextButton(
                onPressed: widget.onUndo,
                child: Text(
                  'Undo',
                  style: AppTypography.custom(
                    size: 14,
                    weight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.md),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return LinearProgressIndicator(
                value: 1.0 - _controller.value,
                minHeight: 3,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.accent.withValues(alpha: 0.7),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
