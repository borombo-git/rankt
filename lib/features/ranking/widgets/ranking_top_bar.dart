import 'package:flutter/material.dart';
import 'package:rankt/shared/theme/app_theme.dart';

class RankingTopBar extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onShare;

  const RankingTopBar({super.key, this.onBack, this.onShare});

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
          _circleButton(Icons.arrow_back_rounded, onBack),
          _circleButton(Icons.ios_share_rounded, onShare),
        ],
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback? onTap) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon),
        color: AppColors.primary,
        iconSize: 22,
        padding: EdgeInsets.zero,
      ),
    );
  }
}
