import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lazx/lazx.dart';
import 'package:rankt/features/home/home_view_model.dart';
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/theme/app_theme.dart';

const _loaderSize = 24.0;
const _loaderStroke = 2.5;

class PromptBuilderCard extends StatefulWidget {
  final HomeViewModel viewModel;

  const PromptBuilderCard({super.key, required this.viewModel});

  @override
  State<PromptBuilderCard> createState() => _PromptBuilderCardState();
}

class _PromptBuilderCardState extends State<PromptBuilderCard> {
  late final TextEditingController _criteriaController;
  StreamSubscription<String>? _criteriaSub;

  HomeViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _criteriaController = TextEditingController(text: vm.criteria.value);

    // Sync external updates (e.g. from suggestion chips) → controller
    _criteriaSub = vm.criteria.stream.listen((value) {
      if (_criteriaController.text != value) {
        _criteriaController.text = value;
        _criteriaController.selection = TextSelection.fromPosition(
          TextPosition(offset: value.length),
        );
      }
    });
  }

  @override
  void dispose() {
    _criteriaSub?.cancel();
    _criteriaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row — "TOP" + count dropdown + category dropdown
          _buildTopRow(),
          const SizedBox(height: AppSpacing.xl),

          // Criteria
          Text(
            'ADDITIONAL CRITERIA',
            style: AppTypography.label.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _criteriaController,
            onChanged: (value) => vm.criteria.push(value),
            maxLines: 4,
            minLines: 3,
            style: AppTypography.body,
            decoration: InputDecoration(
              hintText:
                  'e.g. from the 90s, set in NYC, about entrepreneurship...',
              hintStyle: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
              filled: true,
              fillColor: AppColors.surfaceMuted,
              border: OutlineInputBorder(
                borderRadius: AppRadius.mdBorder,
                borderSide: BorderSide(color: AppColors.borderMuted),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.mdBorder,
                borderSide: BorderSide(color: AppColors.borderMuted),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.mdBorder,
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.all(AppSpacing.md),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Generate button — reacts to criteria, loading, and generation source
          LazxMultiBuilder3<String, bool, GenerationSource>(
            data1: vm.criteria,
            data2: vm.isLoading,
            data3: vm.generationSource,
            builder: (context, criteria, loading, source) {
              final isLoading = loading == true;
              final isBuilderLoading =
                  isLoading && source == GenerationSource.builder;
              final hasCriteria =
                  criteria != null && criteria.trim().isNotEmpty;
              final enabled = hasCriteria && !isLoading;

              return SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.mdBorder,
                    boxShadow: enabled ? AppShadows.primaryButton : [],
                  ),
                  child: ElevatedButton(
                    onPressed: enabled
                        ? () {
                            HapticFeedback.mediumImpact();
                            vm.onGenerate();
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          AppColors.primary.withValues(alpha: 0.4),
                      disabledForegroundColor:
                          Colors.white.withValues(alpha: 0.6),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.mdBorder,
                      ),
                      elevation: 0,
                    ),
                    child: isBuilderLoading
                        ? const SizedBox(
                            width: _loaderSize,
                            height: _loaderSize,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: _loaderStroke,
                            ),
                          )
                        : Text('GENERATE ✨', style: AppTypography.button),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTopRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Text(
            'TOP',
            style: AppTypography.h2.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // Count dropdown
          LazxBuilder<int>(
            data: vm.selectedCount,
            builder: (context, count) => _StyledDropdown<int>(
              value: count!,
              items: const [5, 10, 15, 20],
              labelBuilder: (v) => v.toString(),
              onChanged: (v) => vm.selectedCount.push(v!),
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // Category dropdown
          Expanded(
            child: LazxBuilder<RankCategory>(
              data: vm.selectedCategory,
              builder: (context, category) => _StyledDropdown<RankCategory>(
                value: category!,
                items: RankCategory.values,
                labelBuilder: (v) => v.label,
                onChanged: (v) => vm.selectedCategory.push(v!),
                isExpanded: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable styled dropdown matching the Rankt design.
class _StyledDropdown<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onChanged;
  final bool isExpanded;

  const _StyledDropdown({
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: AppRadius.smBorder,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          isExpanded: isExpanded,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: AppColors.primary,
          ),
          style: AppTypography.custom(
            size: 16,
            weight: FontWeight.w800,
            color: AppColors.primary,
          ),
          dropdownColor: Colors.white,
          alignment: AlignmentDirectional.centerStart,
          selectedItemBuilder: (context) => items
              .map(
                (item) => Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      labelBuilder(item),
                      style: AppTypography.custom(
                        size: 16,
                        weight: FontWeight.w800,
                        color: AppColors.primary,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(labelBuilder(item)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
