import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_radius.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../l10n/l10n.dart';

/// CNIC front/back upload drop zone — mock capture/upload.
class CnicUploadCard extends StatelessWidget {
  const CnicUploadCard({
    super.key,
    required this.title,
    required this.isUploaded,
    this.imagePath,
    required this.onCameraTap,
    required this.onGalleryTap,
  });

  final String title;
  final bool isUploaded;

  /// The photo that was taken or chosen; shown in full inside the card.
  final String? imagePath;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withValues(alpha: 0.6),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(
          color: isUploaded
              ? AppColors.primaryDisplay.withValues(alpha: 0.4)
              : AppColors.borderSubtle,
          width: isUploaded ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: textTheme.headlineSmall),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + AppSpacing.xs,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryDisplay.withValues(alpha: 0.1),
                  borderRadius: AppRadius.pillBorder,
                ),
                child: Text(
                  isUploaded
                      ? context.l10n.cardUploaded
                      : context.l10n.cardRequired,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryDisplay,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (isUploaded && imagePath != null)
            _Preview(
              path: imagePath!,
              onCameraTap: onCameraTap,
              onGalleryTap: onGalleryTap,
            )
          else
            Center(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _UploadActionButton(
                        icon: Icons.photo_camera_outlined,
                        onTap: onCameraTap,
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      _UploadActionButton(
                        icon: Icons.upload_file_outlined,
                        onTap: onGalleryTap,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    isUploaded
                        ? context.l10n.cardCaptured
                        : context.l10n.cardTap,
                    style: textTheme.labelLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.cardSupported,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The captured card, fully visible in a card-shaped frame, with a quick way
/// to replace it.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.path,
    required this.onCameraTap,
    required this.onGalleryTap,
  });

  final String path;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: AppRadius.cardBorder,
          child: AspectRatio(
            // A CNIC is credit-card shaped (85.6 x 54 mm).
            aspectRatio: 1.586,
            child: ColoredBox(
              color: Colors.black,
              child: Image.file(
                File(path),
                // The whole card, never cropped.
                fit: BoxFit.contain,
                cacheWidth: 1200,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.textSecondary,
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onCameraTap,
                icon: const Icon(Icons.photo_camera_outlined, size: 20),
                label: Text(context.l10n.cardRetake),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onGalleryTap,
                icon: const Icon(Icons.photo_library_outlined, size: 20),
                label: Text(context.l10n.cardChoosePhoto),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          context.l10n.cardReplaceHint,
          textAlign: TextAlign.center,
          style: textTheme.labelMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _UploadActionButton extends StatelessWidget {
  const _UploadActionButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceBright.withValues(alpha: 0.2),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 64,
          height: 64,
          child: Icon(icon, color: AppColors.onSurface),
        ),
      ),
    );
  }
}
