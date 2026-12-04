import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_rejection_reason_sheet.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_status_badge.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_tracking_history_card.dart';

class KendalaDetailData {
  const KendalaDetailData({
    required this.ticketCode,
    required this.status,
    required this.createdAt,
    required this.orderStatus,
    required this.isRejected,
    this.rejectionReason,
    this.rejectionEvidenceUrl,
    required this.receiptNumber,
    required this.courierName,
    required this.sellerName,
    required this.ticketType,
    required this.customerName,
    required this.description,
    this.attachmentName,
    required this.transactionValue,
    this.deliveryAttempts = 0,
    this.holdDurationDays = 0,
    this.trackingSteps = const [],
  });

  final String ticketCode;
  final KendalaTicketStatus status;
  final String createdAt;
  final String orderStatus;
  final bool isRejected;
  final String? rejectionReason;
  final String? rejectionEvidenceUrl;
  final String receiptNumber;
  final String courierName;
  final String sellerName;
  final String ticketType;
  final String customerName;
  final String description;
  final String? attachmentName;
  final String transactionValue;
  final int deliveryAttempts;
  final int holdDurationDays;
  final List<KendalaTrackingStep> trackingSteps;

  static const KendalaDetailData dummy = KendalaDetailData(
    ticketCode: 'TIC456789098',
    status: KendalaTicketStatus.perluDitindaklanjuti,
    createdAt: '18 Mei 2026, 10.54',
    orderStatus: 'Dikirim',
    isRejected: false,
    receiptNumber: 'JP45678KJP',
    courierName: 'J&T Express',
    sellerName: 'Nonna Shop',
    ticketType: 'Paket Rusak',
    customerName: 'Riyadi Abednego',
    description:
        'packaging paket rusak tidak sesuai standar keamanan pengiriman',
    attachmentName: 'IMG_3456789.jpg',
    transactionValue: 'Rp 24.190',
    deliveryAttempts: 0,
    holdDurationDays: 0,
    trackingSteps: [
      KendalaTrackingStep(
        title: 'RECEIVED AT SORTING CENTER [SEMARANG]',
        description:
            'Pemberitahuan pemberangkatan telah terkirim ke WA Pelanggan',
        timestamp: '18 Mei 2026, 13.54',
        status: KendalaTrackingStepStatus.success,
      ),
      KendalaTrackingStep(
        title:
            'SHIPMENT RECEIVED BY JNE COUNTER OFFICER AT [PURBALINGGA, KAB.PURBALINGGA]',
        timestamp: '18 Mei 2026, 16.54',
        status: KendalaTrackingStepStatus.warning,
      ),
      KendalaTrackingStep(
        title:
            'SHIPMENT FORWARDED FROM TRANSIT CITY TO DESTINATION CITY [SEMARANG, GAYAM]',
        description: 'Info paket COD hampir sampai telah terkirim ke WA Pelanggan',
        timestamp: '18 Mei 2026, 17.54',
        status: KendalaTrackingStepStatus.error,
      ),
      KendalaTrackingStep(
        title: 'Kendala Pengiriman',
        description: 'Antar Ulang\nKeterangan dari ekspedisi : -',
        timestamp: '19 Mei 2026, 10.54',
        status: KendalaTrackingStepStatus.info,
        evidenceLabel: 'Lihat Bukti',
      ),
      KendalaTrackingStep(
        title: 'PAKET TELAH DITERIMA OLEH SOMA [SEMARANG]',
        timestamp: '19 Mei 2026, 10.54',
        status: KendalaTrackingStepStatus.success,
      ),
    ],
  );
}

class DetailKendalaPage extends StatelessWidget {
  const DetailKendalaPage({
    super.key,
    this.detail,
  });

  final KendalaDetailData? detail;

  Future<void> _copyText(
    BuildContext context, {
    required String value,
    required String label,
  }) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label berhasil disalin'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = detail;

    return Scaffold(
      backgroundColor: data == null ? AppColors.alwaysWhite : AppColors.background,
      appBar: const DsAppBar(title: 'Detail Kendala'),
      body: data == null
          ? const DsEmptyState(
              imagePath: 'assets/images/team/empty_state_feed.svg',
              title: 'Tidak ada detail kendala',
              description:
                  'Detail kendala tidak ditemukan atau sudah tidak valid',
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(context, data),
                  const SizedBox(height: AppSpacing.md3),
                  _buildTicketInfoCard(context, data),
                  const SizedBox(height: AppSpacing.md3),
                  _buildTransactionValueCard(data),
                  const SizedBox(height: AppSpacing.md3),
                  KendalaTrackingHistoryCard(
                    courierName: data.courierName,
                    deliveryAttempts: data.deliveryAttempts,
                    holdDurationDays: data.holdDurationDays,
                    steps: data.trackingSteps,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, KendalaDetailData data) {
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
              Text(
                data.ticketCode,
                style: AppTypography.bodyLgBold.copyWith(
                  color: AppColors.black0A0A,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              InkWell(
                onTap: () => _copyText(
                  context,
                  value: data.ticketCode,
                  label: 'Kode tiket',
                ),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: AppColors.grey600,
                  ),
                ),
              ),
              const Spacer(),
              KendalaStatusBadge(status: data.status),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            data.createdAt,
            style: AppTypography.bodySmMedium.copyWith(
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketInfoCard(BuildContext context, KendalaDetailData data) {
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
          Text(
            'Informasi Tiket',
            style: AppTypography.bodyMdBold.copyWith(
              color: AppColors.black0A0A,
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          _InfoRow(
            label: 'Status Order',
            child: Text(
              data.orderStatus,
              style: AppTypography.bodySmSemiBold.copyWith(
                color: data.isRejected
                    ? AppColors.errorBase
                    : AppColors.warningBase,
              ),
            ),
          ),
          if (data.isRejected) ...[
            const SizedBox(height: AppSpacing.sm),
            _InfoRow(
              label: 'Alasan',
              child: GestureDetector(
                onTap: () => KendalaRejectionReasonSheet.show(
                  context,
                  reason: data.rejectionReason ??
                      'Mohon maaf sebelumnya untuk claim retur dengan resi ini belum bisa kami setujui.',
                  evidenceUrl: data.rejectionEvidenceUrl,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Alasan Penolakan',
                      style: AppTypography.bodySmMedium.copyWith(
                        color: AppColors.errorBase,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.errorBase,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.north_east_rounded,
                      size: 13,
                      color: AppColors.errorBase,
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md3),
          _InfoRow(
            label: 'No Resi',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  data.receiptNumber,
                  style: AppTypography.bodySmMedium.copyWith(
                    color: AppColors.black0A0A,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                InkWell(
                  onTap: () => _copyText(
                    context,
                    value: data.receiptNumber,
                    label: 'Nomor resi',
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.copy_rounded,
                      size: 15,
                      color: AppColors.grey600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          _InfoRow(
            label: 'Ekspedisi',
            child: Text(
              data.courierName,
              style: AppTypography.bodyMdSemiBold.copyWith(
                color: AppColors.errorBase,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          _InfoRow(
            label: 'Seller',
            child: Text(
              data.sellerName,
              style: AppTypography.bodySmMedium.copyWith(
                color: AppColors.black0A0A,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          _InfoRow(
            label: 'Jenis Tiket',
            child: Text(
              data.ticketType,
              style: AppTypography.bodySmMedium.copyWith(
                color: AppColors.black0A0A,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          _InfoRow(
            label: 'Pelanggan',
            child: Text(
              data.customerName,
              style: AppTypography.bodySmMedium.copyWith(
                color: AppColors.black0A0A,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          _InfoRow(
            label: 'Deskripsi',
            child: Text(
              data.description,
              style: AppTypography.bodySmRegular.copyWith(
                color: AppColors.black0A0A,
              ),
            ),
          ),
          if (data.attachmentName != null &&
              data.attachmentName!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md3),
            _InfoRow(
              label: 'Lampiran',
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(AppRadius.md3),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.image_outlined,
                        size: 14,
                        color: AppColors.grey700,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          data.attachmentName!,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmRegular.copyWith(
                            color: AppColors.grey700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTransactionValueCard(KendalaDetailData data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.alwaysWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderColorEAEA),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Nilai Transaksi',
              style: AppTypography.bodyMdSemiBold.copyWith(
                color: AppColors.black0A0A,
              ),
            ),
          ),
          Text(
            data.transactionValue,
            style: AppTypography.bodyLgBold.copyWith(
              color: AppColors.successBase,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: AppTypography.bodySmRegular.copyWith(
              color: AppColors.textDark,
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

