import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';

enum KendalaTrackingStepStatus {
  success,
  warning,
  error,
  info,
}

class KendalaTrackingStep {
  const KendalaTrackingStep({
    required this.title,
    required this.timestamp,
    required this.status,
    this.description,
    this.evidenceLabel,
    this.onEvidenceTap,
  });

  final String title;
  final String timestamp;
  final KendalaTrackingStepStatus status;
  final String? description;
  final String? evidenceLabel;
  final VoidCallback? onEvidenceTap;
}

class KendalaTrackingHistoryCard extends StatelessWidget {
  const KendalaTrackingHistoryCard({
    super.key,
    required this.courierName,
    this.shippingIconUrl,
    required this.deliveryAttempts,
    required this.holdDurationDays,
    required this.steps,
  });

  final String courierName;
  final String? shippingIconUrl;
  final int deliveryAttempts;
  final int holdDurationDays;
  final List<KendalaTrackingStep> steps;

  Color _dotColor(KendalaTrackingStepStatus status) {
    switch (status) {
      case KendalaTrackingStepStatus.success:
        return AppColors.successBase;
      case KendalaTrackingStepStatus.warning:
        return AppColors.warningBase;
      case KendalaTrackingStepStatus.error:
        return AppColors.errorBase;
      case KendalaTrackingStepStatus.info:
        return AppColors.secondaryBase;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.alwaysWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderColorEAEA),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Riwayat Perjalanan',
                  style: AppTypography.bodyMdSemiBold.copyWith(
                    color: AppColors.black0A0A,
                  ),
                ),
              ),
              if (shippingIconUrl != null &&
                  shippingIconUrl!.trim().isNotEmpty)
                DsAppImage(
                  source: shippingIconUrl!,
                  width: 56,
                  height: 22,
                  fit: BoxFit.contain,
                )
              else
                Text(
                  courierName,
                  style: AppTypography.bodyMdSemiBold.copyWith(
                    color: AppColors.errorBase,
                  ),
                ),
            ],
          ),
          if (steps.isEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            const DsEmptyState(
              imagePath: 'assets/images/team/empty_state_feed.svg',
              imageWidth: 160,
              imageHeight: 140,
              title: '',
              description: 'Data riwayat perjalanan tidak di temukan.',
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.md3),
            _SummaryRow(
              label: 'Percobaan pengiriman:',
              value: '${deliveryAttempts}x',
            ),
            const SizedBox(height: AppSpacing.sm),
            _SummaryRow(
              label: 'Lama paket ter-hold:',
              value: '$holdDurationDays hari',
            ),
            const SizedBox(height: AppSpacing.md),
            ...List.generate(steps.length, (index) {
              final step = steps[index];
              final isLast = index == steps.length - 1;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 18,
                      child: Column(
                        children: [
                          const SizedBox(height: 4),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _dotColor(step.status),
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 1.5,
                                margin: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.xs,
                                ),
                                color: AppColors.grey200,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: isLast ? 0 : AppSpacing.md,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    step.title,
                                    style: AppTypography.bodySmSemiBold.copyWith(
                                      color: AppColors.black0A0A,
                                    ),
                                  ),
                                  if (step.description != null &&
                                      step.description!.trim().isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      step.description!,
                                      style:
                                          AppTypography.bodySmRegular.copyWith(
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ],
                                  if (step.evidenceLabel != null &&
                                      step.evidenceLabel!.trim().isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    GestureDetector(
                                      onTap: step.onEvidenceTap,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            step.evidenceLabel!,
                                            style: AppTypography.bodySmMedium
                                                .copyWith(
                                              color: AppColors.secondaryBase,
                                              decoration:
                                                  TextDecoration.underline,
                                              decorationColor:
                                                  AppColors.secondaryBase,
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          const Icon(
                                            Icons.north_east_rounded,
                                            size: 13,
                                            color: AppColors.secondaryBase,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              step.timestamp,
                              style: AppTypography.bodySmRegular.copyWith(
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodySmMedium.copyWith(
              color: AppColors.textDark,
            ),
          ),
        ),
        Text(
          value,
          style: AppTypography.bodySmSemiBold.copyWith(
            color: AppColors.black0A0A,
          ),
        ),
      ],
    );
  }
}

