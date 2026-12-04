import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';

class KendalaRejectionReasonSheet extends StatelessWidget {
  const KendalaRejectionReasonSheet({
    super.key,
    required this.reason,
    this.evidenceUrl,
    this.onEvidenceTap,
  });

  final String reason;
  final String? evidenceUrl;
  final VoidCallback? onEvidenceTap;

  static Future<void> show(
    BuildContext context, {
    required String reason,
    String? evidenceUrl,
    VoidCallback? onEvidenceTap,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => KendalaRejectionReasonSheet(
        reason: reason,
        evidenceUrl: evidenceUrl,
        onEvidenceTap: onEvidenceTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgPopup,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(30),
        ),
        border: Border.all(
          color: AppColors.alwaysWhite,
          width: 1,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: 36),
              Expanded(
                child: Text(
                  'Alasan Penolakan',
                  textAlign: TextAlign.center,
                  style: AppTypography.headingXs.copyWith(
                    color: AppColors.black0A0A,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.alwaysWhite,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.grey700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.alwaysWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reason,
                  style: AppTypography.bodySmRegular.copyWith(
                    color: AppColors.black,
                    height: 1.5,
                  ),
                ),
                if (evidenceUrl != null && evidenceUrl!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  GestureDetector(
                    onTap: onEvidenceTap,
                    child: Text(
                      evidenceUrl!,
                      style: AppTypography.bodySmMedium.copyWith(
                        color: AppColors.secondaryBase,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.secondaryBase,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          DsButton(
            text: 'Kembali',
            height: 44,
            borderRadius: AppRadius.md,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

