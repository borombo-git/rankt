import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lazx/lazx.dart';
import 'package:rankt/features/home/home_view_model.dart';
import 'package:rankt/shared/theme/app_theme.dart';

const _loaderSize = 24.0;

class FreeformInput extends StatefulWidget {
  final HomeViewModel viewModel;

  const FreeformInput({super.key, required this.viewModel});

  @override
  State<FreeformInput> createState() => _FreeformInputState();
}

class _FreeformInputState extends State<FreeformInput> {
  bool _hasText = false;
  late final TextEditingController _controller;
  StreamSubscription<String>? _freeformSub;

  HomeViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: vm.freeformQuery.value);
    _hasText = vm.freeformQuery.value.trim().isNotEmpty;

    // Sync external updates (e.g. clear after generation) → controller
    _freeformSub = vm.freeformQuery.stream.listen((value) {
      if (_controller.text != value) {
        _controller.text = value;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: value.length),
        );
      }
      final hasText = value.trim().isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
      }
    });
  }

  @override
  void dispose() {
    _freeformSub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final hasText = value.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
    vm.freeformQuery.push(value);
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
              controller: _controller,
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
          // Send button — reacts to loading + generation source
          LazxMultiBuilder2<bool, GenerationSource>(
            data1: vm.isLoading,
            data2: vm.generationSource,
            builder: (context, loading, source) {
              final isLoading = loading == true;
              final isFreeformLoading =
                  isLoading && source == GenerationSource.freeform;
              final enabled = _hasText && !isLoading;

              return DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.smBorder,
                  boxShadow: enabled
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
                  color: enabled
                      ? AppColors.accent
                      : AppColors.accent.withValues(alpha: 0.4),
                  borderRadius: AppRadius.smBorder,
                  child: InkWell(
                    onTap: enabled
                        ? () {
                            HapticFeedback.mediumImpact();
                            vm.onFreeformSend();
                          }
                        : null,
                    borderRadius: AppRadius.smBorder,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: isFreeformLoading
                            ? const SizedBox(
                                width: _loaderSize,
                                height: _loaderSize,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Icon(
                                Icons.arrow_forward_rounded,
                                color: Colors.white.withValues(
                                  alpha: enabled ? 1.0 : 0.6,
                                ),
                                size: 24,
                              ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
