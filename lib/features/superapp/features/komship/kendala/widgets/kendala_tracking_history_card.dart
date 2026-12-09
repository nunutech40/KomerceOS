import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';

enum KendalaTrackingStepStatus {
  success,
  warning,
  error,
  info,
}

class KendalaTrackingEvidence {
  const KendalaTrackingEvidence({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;
}

class KendalaTrackingStep {
  const KendalaTrackingStep({
    required this.title,
    required this.timestamp,
    required this.status,
    this.description,
    this.evidenceLabel,
    this.onEvidenceTap,
    this.evidences = const [],
  });

  final String title;
  final String timestamp;
  final KendalaTrackingStepStatus status;
  final String? description;
  final String? evidenceLabel;
  final VoidCallback? onEvidenceTap;
  final List<KendalaTrackingEvidence> evidences;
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
              imagePath: 'assets/images/superapp/setting/bank_account_empty.svg',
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
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.xs,
                                ),
                                child: CustomPaint(
                                  size: const Size(1.5, double.infinity),
                                  painter: _DashedVerticalLinePainter(
                                    color: AppColors.grey200,
                                  ),
                                ),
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
                                  if (step.evidences.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    Wrap(
                                      spacing: AppSpacing.md,
                                      runSpacing: AppSpacing.xs,
                                      children: step.evidences
                                          .map(
                                            (evidence) => _EvidenceLink(
                                              label: evidence.label,
                                              onTap: evidence.onTap,
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ] else if (step.evidenceLabel != null &&
                                      step.evidenceLabel!.trim().isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    _EvidenceLink(
                                      label: step.evidenceLabel!,
                                      onTap: step.onEvidenceTap,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              step.timestamp,
                              style: AppTypography.bodySmMedium.copyWith(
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

class _EvidenceLink extends StatelessWidget {
  const _EvidenceLink({
    required this.label,
    this.onTap,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.bodySmMedium.copyWith(
              color: AppColors.secondaryBase,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.secondaryBase,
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
    );
  }
}

class _DashedVerticalLinePainter extends CustomPainter {
  const _DashedVerticalLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    const dashHeight = 4.0;
    const dashGap = 3.0;
    double y = 0;
    final x = size.width / 2;

    while (y < size.height) {
      final endY = (y + dashHeight).clamp(0.0, size.height);
      canvas.drawLine(Offset(x, y), Offset(x, endY), paint);
      y += dashHeight + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedVerticalLinePainter oldDelegate) {
    return oldDelegate.color != color;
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

