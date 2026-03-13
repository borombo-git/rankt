import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lazx/lazx.dart';
import 'package:rankt/features/history/history_bottom_sheet.dart';
import 'package:rankt/features/home/home_view_model.dart';
import 'package:rankt/features/home/widgets/freeform_input.dart';
import 'package:rankt/features/home/widgets/home_top_bar.dart';
import 'package:rankt/features/home/widgets/prompt_builder_card.dart';
import 'package:rankt/features/home/widgets/suggestion_chips.dart';
import 'package:rankt/shared/services/openai_service.dart';
import 'package:rankt/shared/theme/app_theme.dart';
import 'package:rankt/shared/widgets/error_toast.dart';

class HomeView extends LazxView<HomeViewModel> {
  @override
  HomeViewModel getViewModel() => HomeViewModel();

  @override
  Widget build(BuildContext context, HomeViewModel viewModel) {
    return _ErrorListener(
      errorData: viewModel.error,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),

                // Top bar — logo + history
                HomeTopBar(onHistoryTap: () {
                  HistoryBottomSheet.show(context);
                }),
                const SizedBox(height: AppSpacing.xxl),

                // Headline — "What would you like to rank?"
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: _buildHeadline(),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Suggestion chips
                SuggestionChips(
                  suggestions: HomeViewModel.suggestedQueries,
                  onTap: viewModel.selectSuggestion,
                ),
                const SizedBox(height: AppSpacing.xl),

                // Prompt builder card
                PromptBuilderCard(viewModel: viewModel),
                const SizedBox(height: AppSpacing.xl),

                // "OR" divider
                _buildOrDivider(),
                const SizedBox(height: AppSpacing.xl),

                // Freeform input
                FreeformInput(viewModel: viewModel),
                const SizedBox(height: AppSpacing.xxxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeadline() {
    return RichText(
      text: TextSpan(
        style: AppTypography.h1,
        children: [
          const TextSpan(text: 'What do you\nwant to '),
          TextSpan(
            text: 'rank',
            style: AppTypography.h1.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: AppColors.accent,
              decorationThickness: 2,
              color: AppColors.primary,
            ),
          ),
          const TextSpan(text: '?'),
        ],
      ),
    );
  }

  Widget _buildOrDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppColors.borderMuted)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text('OR', style: AppTypography.labelUppercase),
          ),
          const Expanded(child: Divider(color: AppColors.borderMuted)),
        ],
      ),
    );
  }
}

/// Listens to the error stream and shows toast on non-null errors.
class _ErrorListener extends StatefulWidget {
  final LazxData<Object?> errorData;
  final Widget child;

  const _ErrorListener({required this.errorData, required this.child});

  @override
  State<_ErrorListener> createState() => _ErrorListenerState();
}

class _ErrorListenerState extends State<_ErrorListener> {
  StreamSubscription<Object?>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.errorData.stream.listen(_onError);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _onError(Object? err) {
    if (err == null) return;
    if (!context.mounted) return;

    if (err is RanktException) {
      ErrorToast.show(context, err.error, customMessage: err.message);
    } else {
      ErrorToast.show(context, RanktError.unknown);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
