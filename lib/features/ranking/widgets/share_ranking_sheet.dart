import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rankt/features/ranking/widgets/share_image_builder.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/theme/app_theme.dart';
import 'package:rankt/shared/utils/logger.dart';
import 'package:rankt/shared/widgets/success_toast.dart';
import 'package:share_plus/share_plus.dart';

/// Full-screen bottom sheet for sharing a ranking as an image.
class ShareRankingSheet extends StatefulWidget {
  final Ranking ranking;

  const ShareRankingSheet({super.key, required this.ranking});

  static Future<void> show(BuildContext context, {required Ranking ranking}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (_) => ShareRankingSheet(ranking: ranking),
    );
  }

  @override
  State<ShareRankingSheet> createState() => _ShareRankingSheetState();
}

class _ShareRankingSheetState extends State<ShareRankingSheet> {
  final _repaintKey = GlobalKey();
  bool _isProcessing = false;

  Future<Uint8List> _captureImage() async {
    final boundary = _repaintKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('RepaintBoundary not found — cannot capture image');
    }
    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<File> _saveToTempFile(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/rankt_${widget.ranking.id}.png');
    await file.writeAsBytes(bytes);
    return file;
  }

  Future<void> _onShare() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      AppLogger.share.info('Capturing image for share...');
      final bytes = await _captureImage();
      final file = await _saveToTempFile(bytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Check out ${widget.ranking.title} from Rankt 👑',
      );

      AppLogger.share.info('Share completed');
    } catch (e) {
      AppLogger.share.error('Share failed', e);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _onDownload() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      AppLogger.share.info('Capturing image for download...');
      final bytes = await _captureImage();
      final file = await _saveToTempFile(bytes);

      await Gal.putImage(file.path);
      HapticFeedback.mediumImpact();

      AppLogger.share.info('Image saved to gallery');

      if (mounted) {
        Navigator.pop(context);
        SuccessToast.show(context, message: 'Image saved to gallery');
      }
    } catch (e) {
      AppLogger.share.error('Download failed', e);
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      child: SafeArea(
        bottom: true,
        child: Column(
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
            const SizedBox(height: AppSpacing.sm),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                  ),

                  // Title
                  Expanded(
                    child: Text(
                      'Share Ranking',
                      style: AppTypography.h3,
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Spacer for centering
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // "STORY PREVIEW" label
            Text(
              'STORY PREVIEW',
              style: AppTypography.custom(
                size: 12,
                weight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Preview — extends behind the button shelf
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: ClipRRect(
                    borderRadius: AppRadius.lgBorder,
                    child: FittedBox(
                      child: RepaintBoundary(
                        key: _repaintKey,
                        child: ShareImageBuilder(ranking: widget.ranking),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Button shelf — white bg that overlaps the preview
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              padding: const EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                top: AppSpacing.xl,
                bottom: AppSpacing.lg,
              ),
              child: Column(
                children: [
                  // Share button (primary)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _onShare,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.fullBorder,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.ios_share_rounded, size: 20),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Share',
                            style: AppTypography.custom(
                              size: 14,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Download button (outlined)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _isProcessing ? null : _onDownload,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.fullBorder,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.download_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Download',
                            style: AppTypography.custom(
                              size: 14,
                              weight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
