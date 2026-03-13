import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rankt/shared/theme/app_theme.dart';

class FreeformInput extends StatefulWidget {
  final ValueChanged<String> onChanged;
  final VoidCallback onSend;

  const FreeformInput({
    super.key,
    required this.onChanged,
    required this.onSend,
  });

  @override
  State<FreeformInput> createState() => _FreeformInputState();
}

class _FreeformInputState extends State<FreeformInput> {
  bool _hasText = false;

  void _onChanged(String value) {
    final hasText = value.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextField(
              onChanged: _onChanged,
              minLines: 2,
              maxLines: 3,
              style: AppTypography.body,
              decoration: InputDecoration(
                hintText: 'Ask anything... e.g. Best pizza in Brooklyn',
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
                  borderSide:
                      BorderSide(color: AppColors.primary, width: 1.5),
                ),
                contentPadding: const EdgeInsets.all(AppSpacing.md),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadius.smBorder,
              boxShadow: _hasText
                  ? [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Material(
              color: _hasText
                  ? AppColors.accent
                  : AppColors.accent.withValues(alpha: 0.4),
              borderRadius: AppRadius.smBorder,
              child: InkWell(
                onTap: _hasText
                    ? () {
                        HapticFeedback.mediumImpact();
                        widget.onSend();
                      }
                    : null,
                borderRadius: AppRadius.smBorder,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color:
                        Colors.white.withValues(alpha: _hasText ? 1.0 : 0.6),
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
