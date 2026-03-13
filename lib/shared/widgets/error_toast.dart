import 'package:flutter/material.dart';
import 'package:rankt/shared/services/openai_service.dart';
import 'package:rankt/shared/theme/app_theme.dart';

/// Overlay-based top toast for displaying errors with slide-down + fade animation.
class ErrorToast {
  ErrorToast._();

  /// Shows an error toast at the top of the screen.
  static void show(
    BuildContext context,
    RanktError error, {
    String? customMessage,
  }) {
    if (!context.mounted) return;

    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => _ErrorToastWidget(
        error: error,
        customMessage: customMessage,
        onDismiss: () {
          entry.remove();
        },
      ),
    );

    overlay.insert(entry);
  }
}

class _ErrorToastWidget extends StatefulWidget {
  final RanktError error;
  final String? customMessage;
  final VoidCallback onDismiss;

  const _ErrorToastWidget({
    required this.error,
    required this.onDismiss,
    this.customMessage,
  });

  @override
  State<_ErrorToastWidget> createState() => _ErrorToastWidgetState();
}

class _ErrorToastWidgetState extends State<_ErrorToastWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);

    _controller.forward();

    // Auto-dismiss after 3 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        _controller.reverse().then((_) {
          if (mounted) widget.onDismiss();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ({String emoji, String title, String description}) _errorContent() {
    return switch (widget.error) {
      RanktError.networkError => (
        emoji: '📡',
        title: 'No connection',
        description: 'Check your internet and try again.',
      ),
      RanktError.serviceError => (
        emoji: '⚙️',
        title: 'Something went wrong',
        description: 'Please try again later.',
      ),
      RanktError.invalidPrompt => (
        emoji: '🤔',
        title: 'Not a ranking request',
        description: widget.customMessage ??
            'Try asking for a top 10, best of, or similar ranking.',
      ),
      RanktError.unknown => (
        emoji: '❌',
        title: 'Unexpected error',
        description: 'Something went wrong. Please try again.',
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final content = _errorContent();
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: topPadding + AppSpacing.sm,
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius: AppRadius.mdBorder,
                border: Border.all(color: AppColors.errorBorder),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.error.withValues(alpha: 0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(content.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          content.title,
                          style: AppTypography.custom(
                            size: 14,
                            weight: FontWeight.w700,
                            color: AppColors.error,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          content.description,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.error.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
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
}
