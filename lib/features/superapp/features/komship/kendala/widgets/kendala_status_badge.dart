import 'package:flutter/material.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';

enum KendalaTicketStatus {
  perluDitindaklanjuti,
  belumDiproses,
  sedangDiproses,
  selesai,
  batal,
}

extension KendalaTicketStatusX on KendalaTicketStatus {
  String get label {
    switch (this) {
      case KendalaTicketStatus.perluDitindaklanjuti:
        return 'Perlu Ditindaklanjuti';
      case KendalaTicketStatus.belumDiproses:
        return 'Belum Diproses';
      case KendalaTicketStatus.sedangDiproses:
        return 'Sedang Diproses';
      case KendalaTicketStatus.selesai:
        return 'Selesai';
      case KendalaTicketStatus.batal:
        return 'Batal';
    }
  }

  Color get backgroundColor {
    switch (this) {
      case KendalaTicketStatus.perluDitindaklanjuti:
        return const Color(0xFFFFF7F7);
      case KendalaTicketStatus.belumDiproses:
        return const Color(0xFFF9F9F9);
      case KendalaTicketStatus.sedangDiproses:
        return const Color(0xFFFFFAB8);
      case KendalaTicketStatus.selesai:
        return const Color(0xFFE6F6EB);
      case KendalaTicketStatus.batal:
        return const Color(0xFFF9F9F9);
    }
  }

  Color get textColor {
    switch (this) {
      case KendalaTicketStatus.perluDitindaklanjuti:
        return AppColors.errorBase;
      case KendalaTicketStatus.belumDiproses:
        return AppColors.grey700;
      case KendalaTicketStatus.sedangDiproses:
        return AppColors.warningDark;
      case KendalaTicketStatus.selesai:
        return AppColors.successBase;
      case KendalaTicketStatus.batal:
        return AppColors.grey700;
    }
  }
}

class KendalaStatusBadge extends StatelessWidget {
  const KendalaStatusBadge({
    super.key,
    required this.status,
  });

  final KendalaTicketStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        status.label,
        style: AppTypography.bodySmMedium.copyWith(
          color: status.textColor,
          fontSize: 11,
        ),
      ),
    );
  }
}

