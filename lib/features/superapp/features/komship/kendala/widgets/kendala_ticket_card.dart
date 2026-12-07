import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_status_badge.dart';

class KendalaTicketItem {
  const KendalaTicketItem({
    this.ticketId,
    required this.ticketCode,
    required this.receiptNumber,
    required this.courierName,
    required this.status,
    required this.ticketType,
    required this.customerName,
    required this.createdAt,
    required this.createdDate,
    this.soldBy,
  });

  final int? ticketId;
  final String ticketCode;
  final String receiptNumber;
  final String courierName;
  final KendalaTicketStatus status;
  final String ticketType;
  final String customerName;
  final String createdAt;
  final DateTime createdDate;
  final String? soldBy;
}

class KendalaTicketCard extends StatelessWidget {
  const KendalaTicketCard({
    super.key,
    required this.ticket,
    required this.onDetailTap,
  });

  final KendalaTicketItem ticket;
  final VoidCallback onDetailTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md2),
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
                  ticket.ticketCode,
                  style: AppTypography.bodyLgBold.copyWith(
                    color: AppColors.black0A0A,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              KendalaStatusBadge(status: ticket.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Jenis Tiket',
            style: AppTypography.bodySmRegular.copyWith(
              color: AppColors.textDark,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            ticket.ticketType,
            style: AppTypography.bodyMdMedium.copyWith(
              color: AppColors.black0A0A,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Nama Pelanggan',
            style: AppTypography.bodySmRegular.copyWith(
              color: AppColors.textDark,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            ticket.customerName,
            style: AppTypography.bodyMdMedium.copyWith(
              color: AppColors.black0A0A,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dibuat',
                      style: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.textDark,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      ticket.createdAt,
                      style: AppTypography.bodySmRegular.copyWith(
                        color: AppColors.grey700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 112,
                child: DsButton(
                  text: 'Cek Detail',
                  height: 32,
                  borderRadius: AppRadius.md,
                  textStyle: AppTypography.bodySmSemiBold.copyWith(
                    color: AppColors.alwaysWhite,
                  ),
                  onPressed: onDetailTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

