// Stitch: Identity Verification - Upload CNIC (b3a022d3)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_icons.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/votechain_primary_button.dart';
import '../../../../shared/widgets/votechain_page_header.dart'
    show VoteChainAppBar;
import '../providers/verification_providers.dart';
import '../../../authentication/presentation/auth_routes.dart';
import '../verification_routes.dart';
import '../widgets/cnic_upload_card.dart';
import '../widgets/verification_security_tile.dart';
import '../widgets/verification_step_header.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/error_messages.dart';

/// Upload CNIC front/back — step 2 of 4.
class UploadCnicPage extends ConsumerWidget {
  const UploadCnicPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(verificationFlowControllerProvider);
    final controller = ref.read(verificationFlowControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      appBar: VoteChainAppBar(
        showBrand: true,
        showBack: true,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AuthRoutes.register),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.lg,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const VerificationStepHeader(),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    context.l10n.uploadTitle,
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    context.l10n.uploadBody,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  VerificationSecurityTile(
                    icon: AppIcons.lock,
                    title: context.l10n.uploadEncTitle,
                    subtitle: context.l10n.uploadEncSub,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  VerificationSecurityTile(
                    icon: AppIcons.documentScanner,
                    title: context.l10n.uploadOcrTitle,
                    subtitle: context.l10n.uploadOcrSub,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  VerificationSecurityTile(
                    icon: AppIcons.verifiedUser,
                    title: context.l10n.uploadPrivacyTitle,
                    subtitle: context.l10n.uploadPrivacySub,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  CnicUploadCard(
                    title: context.l10n.uploadFront,
                    isUploaded: state.frontUploaded,
                    imagePath: state.cnicFrontImagePath,
                    onCameraTap: () =>
                        controller.pickFrontImage(ImageSource.camera),
                    onGalleryTap: () =>
                        controller.pickFrontImage(ImageSource.gallery),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CnicUploadCard(
                    title: context.l10n.uploadBack,
                    isUploaded: state.backUploaded,
                    imagePath: state.cnicBackImagePath,
                    onCameraTap: () =>
                        controller.pickBackImage(ImageSource.camera),
                    onGalleryTap: () =>
                        controller.pickBackImage(ImageSource.gallery),
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      context.localize(state.errorMessage!),
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  VoteChainPrimaryButton(
                    label: context.l10n.commonContinue,
                    icon: AppIcons.arrowForward,
                    onPressed: state.canContinueUpload
                        ? () => context.go(VerificationRoutes.scanning)
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
