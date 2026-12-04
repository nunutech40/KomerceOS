import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_status_badge.dart';

class KendalaSummaryCard extends StatelessWidget {
  const KendalaSummaryCard({
    super.key,
    required this.totalTickets,
    required this.perluDitindaklanjutiCount,
    required this.belumDiprosesCount,
    required this.sedangDiprosesCount,
    required this.selesaiCount,
    this.selectedStatus,
    this.onTotalTap,
    this.onStatusTap,
  });

  final int totalTickets;
  final int perluDitindaklanjutiCount;
  final int belumDiprosesCount;
  final int sedangDiprosesCount;
  final int selesaiCount;
  final KendalaTicketStatus? selectedStatus;
  final VoidCallback? onTotalTap;
  final ValueChanged<KendalaTicketStatus>? onStatusTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F7),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: const Color(0xFFFFDBDC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.infoOrange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.alwaysWhite,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Summary',
                    style: AppTypography.bodyMdSemiBold.copyWith(
                      color: AppColors.black0A0A,
                    ),
                  ),
                  Text(
                    'Status Tiket',
                    style: AppTypography.bodySmRegular.copyWith(
                      color: AppColors.textDark,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md3),
          _SummaryMetricBox(
            label: 'Total Tiket Kendala',
            value: '$totalTickets Tiket',
            isActive: selectedStatus == null,
            onTap: onTotalTap,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _SummaryMetricBox(
                  label: 'Perlu Ditindaklanjuti',
                  value: '$perluDitindaklanjutiCount Tiket',
                  isActive:
                      selectedStatus == KendalaTicketStatus.perluDitindaklanjuti,
                  onTap: onStatusTap == null
                      ? null
                      : () =>
                          onStatusTap!(KendalaTicketStatus.perluDitindaklanjuti),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _SummaryMetricBox(
                  label: 'Belum Diproses',
                  value: '$belumDiprosesCount Tiket',
                  isActive:
                      selectedStatus == KendalaTicketStatus.belumDiproses,
                  onTap: onStatusTap == null
                      ? null
                      : () => onStatusTap!(KendalaTicketStatus.belumDiproses),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _SummaryMetricBox(
                  label: 'Sedang Diproses',
                  value: '$sedangDiprosesCount Tiket',
                  isActive:
                      selectedStatus == KendalaTicketStatus.sedangDiproses,
                  onTap: onStatusTap == null
                      ? null
                      : () => onStatusTap!(KendalaTicketStatus.sedangDiproses),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _SummaryMetricBox(
                  label: 'Selesai',
                  value: '$selesaiCount Tiket',
                  isActive: selectedStatus == KendalaTicketStatus.selesai,
                  onTap: onStatusTap == null
                      ? null
                      : () => onStatusTap!(KendalaTicketStatus.selesai),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricBox extends StatelessWidget {
  const _SummaryMetricBox({
    required this.label,
    required this.value,
    this.isActive = false,
    this.onTap,
  });

  final String label;
  final String value;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor =
        isActive ? const Color(0xFFFFF4ED) : AppColors.alwaysWhite;
    final borderColor =
        isActive ? const Color(0xFFFFD0B5) : AppColors.borderColorEAEA;

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md3,
            vertical: AppSpacing.sm + 2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.textDark,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  if (isActive) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryBase,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                value,
                style: AppTypography.bodyMdBold.copyWith(
                  color: AppColors.black0A0A,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

