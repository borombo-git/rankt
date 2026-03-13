import 'package:flutter/material.dart';
import 'package:rankt/shared/theme/app_theme.dart';

class HomeTopBar extends StatelessWidget {
  final VoidCallback? onHistoryTap;

  const HomeTopBar({super.key, this.onHistoryTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('RANKT', style: AppTypography.logo),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: onHistoryTap,
              icon: const Icon(Icons.history_rounded),
              color: AppColors.primary,
              iconSize: 22,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
