import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/common/utils/currency_format.dart';
import 'package:komtim_partner/core/domain/entities/awb_history_model.dart';
import 'package:komtim_partner/core/domain/entities/partner_sla_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_detail_model.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/bloc/kendala_detail_bloc.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_detail_shimmer.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_rejection_reason_sheet.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_status_badge.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_tracking_history_card.dart';
import 'package:url_launcher/url_launcher.dart';

class KendalaDetailRouteArgs {
  const KendalaDetailRouteArgs({
    required this.ticketId,
    this.awb,
    this.createdAt,
  });

  final int ticketId;
  final String? awb;
  final String? createdAt;
}

class KendalaDetailData {
  const KendalaDetailData({
    required this.ticketCode,
    required this.status,
    required this.createdAt,
    required this.orderStatus,
    this.claimStatus,
    required this.isRejected,
    this.rejectionReason,
    this.rejectionEvidenceUrl,
    required this.receiptNumber,
    required this.courierName,
    this.shippingIconUrl,
    required this.sellerName,
    required this.ticketType,
    required this.customerName,
    this.customerPhone,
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
  final int? claimStatus;
  final bool isRejected;
  final String? rejectionReason;
  final String? rejectionEvidenceUrl;
  final String receiptNumber;
  final String courierName;
  final String? shippingIconUrl;
  final String sellerName;
  final String ticketType;
  final String customerName;
  final String? customerPhone;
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
    this.createdAt,
  });

  final KendalaDetailData? detail;
  final String? createdAt;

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

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String? _normalizeWaPhone(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('0')) {
      return '+62${trimmed.substring(1)}';
    }
    if (trimmed.startsWith('6')) {
      return '+$trimmed';
    }
    if (trimmed.startsWith('+')) {
      return trimmed;
    }
    return '62$trimmed';
  }

  Future<void> _showImagePreview(BuildContext context, String imageUrl) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4,
                child: Center(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.alwaysWhite,
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 48,
                          color: AppColors.alwaysWhite,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(dialogContext).padding.top + 12,
              right: 16,
              child: IconButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: AppColors.alwaysWhite,
                ),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  KendalaTicketStatus _mapTicketStatus(int? code) {
    switch (code) {
      case 0:
        return KendalaTicketStatus.perluDitindaklanjuti;
      case 1:
        return KendalaTicketStatus.belumDiproses;
      case 2:
        return KendalaTicketStatus.sedangDiproses;
      case 3:
        return KendalaTicketStatus.selesai;
      case 4:
        return KendalaTicketStatus.batal;
      default:
        return KendalaTicketStatus.belumDiproses;
    }
  }

  String _formatDate(String raw) {
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    return DateFormat('dd MMM yyyy, HH.mm', 'id_ID').format(parsed.toLocal());
  }

  KendalaTrackingStepStatus _mapStepStatus(AwbHistoryItemModel item) {
    final status = item.status.trim().toLowerCase();
    final code = item.code.trim().toLowerCase();
    if (status == 'pickup' ||
        status.contains('pickup') ||
        status.contains('deliver') ||
        status.contains('diterima') ||
        code == 'dlv' ||
        code == 'bkd') {
      return KendalaTrackingStepStatus.success;
    }
    if (status == 'problem' || status.contains('problem')) {
      return KendalaTrackingStepStatus.info;
    }
    if (status == 'process' || status.contains('process')) {
      return KendalaTrackingStepStatus.warning;
    }
    if (status.contains('retur') || status.contains('fail')) {
      return KendalaTrackingStepStatus.error;
    }
    return KendalaTrackingStepStatus.warning;
  }

  KendalaDetailData _mapFromModels(
    BuildContext context,
    TicketDetailModel model,
    AwbCheckModel? awb,
    PartnerSlaModel? sla,
  ) {
    final steps = (awb?.history ?? const <AwbHistoryItemModel>[]).map((item) {
      final isProblem = item.status.trim().toLowerCase() == 'problem';
      final proofUrls = isProblem ? item.allProofUrls : const <String>[];
      final evidences = List.generate(proofUrls.length, (index) {
        final url = proofUrls[index];
        final label =
            proofUrls.length == 1 ? 'Lihat Bukti' : 'Lihat Bukti ${index + 1}';
        return KendalaTrackingEvidence(
          label: label,
          onTap: () => _showImagePreview(context, url),
        );
      });
      final notes = item.notes?.trim();
      final hasNotes = notes != null && notes.isNotEmpty;
      final stepTitle = isProblem
          ? 'Kendala Pengiriman'
          : (item.desc.isNotEmpty ? item.desc : item.status);
      final stepDescription = isProblem
          ? 'Keterangan dari ekspedisi : ${hasNotes ? notes : '-'}'
          : (hasNotes ? notes : null);
      return KendalaTrackingStep(
        title: stepTitle,
        description: stepDescription,
        timestamp: _formatDate(item.date),
        status: _mapStepStatus(item),
        evidences: evidences,
      );
    }).toList();

    final displayDate = (createdAt != null && createdAt!.trim().isNotEmpty)
        ? createdAt!
        : _formatDate(model.dateUpdated);

    final claimStatus = model.claimRetur?.statusClaim;
    final isClaimRejected = claimStatus == 2;

    return KendalaDetailData(
      ticketCode: model.ticketNo,
      status: _mapTicketStatus(model.ticketStatus),
      createdAt: displayDate,
      orderStatus: model.orderStatus,
      claimStatus: claimStatus,
      isRejected: isClaimRejected,
      rejectionReason: model.claimRetur?.notes,
      receiptNumber: model.noResi,
      courierName: model.shipping,
      shippingIconUrl: awb?.shippingIcon,
      sellerName: model.partnerName,
      ticketType: model.ticketType,
      customerName: model.customerName,
      customerPhone: model.customerPhone,
      description: model.description,
      attachmentName: model.files.isNotEmpty ? model.files.first : null,
      transactionValue:
          CurrencyFormat.convertToIdrWithSpasi(model.grandTotal, 0),
      deliveryAttempts: sla?.deliveryAttempt ?? 0,
      holdDurationDays: sla?.holdPackageDays ?? 0,
      trackingSteps: steps,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (detail != null) {
      return _buildScaffold(context, detail);
    }

    return BlocBuilder<KendalaDetailBloc, KendalaDetailState>(
      builder: (context, state) {
        if (state.status == KendalaDetailStatus.initial ||
            state.status == KendalaDetailStatus.loading) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            appBar: DsAppBar(title: 'Detail Kendala'),
            body: KendalaDetailShimmer(),
          );
        }

        if (state.status == KendalaDetailStatus.error || state.detail == null) {
          return _buildScaffold(context, null);
        }

        final mapped = _mapFromModels(
          context,
          state.detail!,
          state.awbHistory,
          state.sla,
        );
        return _buildScaffold(context, mapped);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, KendalaDetailData? data) {
    return Scaffold(
      backgroundColor: data == null ? AppColors.alwaysWhite : AppColors.background,
      appBar: const DsAppBar(title: 'Detail Kendala'),
      body: data == null
          ? const DsEmptyState(
              imagePath: 'assets/images/superapp/setting/bank_account_empty.svg',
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
                    shippingIconUrl: data.shippingIconUrl,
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
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: SvgPicture.asset(
                    'assets/images/superapp/ic_copy.svg',
                    width: 16,
                    height: 16,
                    colorFilter: const ColorFilter.mode(
                      AppColors.grey600,
                      BlendMode.srcIn,
                    ),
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

  ({String text, Color color})? _claimStatusDisplay(int? claimStatus) {
    switch (claimStatus) {
      case 0:
        return (text: ' - Claim on Review', color: AppColors.warningBase);
      case 1:
        return (text: ' - Claim Sukses', color: AppColors.successBase);
      case 2:
        return (text: ' - Claim Ditolak', color: AppColors.errorBase);
      default:
        return null;
    }
  }

  Widget _buildTicketInfoCard(BuildContext context, KendalaDetailData data) {
    final claimDisplay = _claimStatusDisplay(data.claimStatus);
    final normalizedPhone = _normalizeWaPhone(data.customerPhone);
    final attachmentUrl = data.attachmentName?.trim();
    final hasAttachment = attachmentUrl != null && attachmentUrl.isNotEmpty;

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
            child: Text.rich(
              TextSpan(
                text: data.orderStatus,
                style: AppTypography.bodySmSemiBold.copyWith(
                  color: data.isRejected
                      ? AppColors.errorBase
                      : AppColors.warningBase,
                ),
                children: [
                  if (claimDisplay != null)
                    TextSpan(
                      text: claimDisplay.text,
                      style: AppTypography.bodySmSemiBold.copyWith(
                        color: claimDisplay.color,
                      ),
                    ),
                ],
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
                  reason: (data.rejectionReason != null &&
                          data.rejectionReason!.trim().isNotEmpty)
                      ? data.rejectionReason!
                      : 'Mohon maaf sebelumnya untuk claim retur dengan resi ini belum bisa kami setujui.',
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
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: SvgPicture.asset(
                      'assets/images/superapp/ic_copy.svg',
                      width: 15,
                      height: 15,
                      colorFilter: const ColorFilter.mode(
                        AppColors.grey600,
                        BlendMode.srcIn,
                      ),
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    data.customerName,
                    style: AppTypography.bodySmMedium.copyWith(
                      color: AppColors.black0A0A,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                InkWell(
                  onTap: normalizedPhone != null
                      ? () => _openUrl('https://wa.me/$normalizedPhone')
                      : null,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: SvgPicture.asset(
                      'assets/images/superapp/auth/ic_wa_two_fa.svg',
                      width: 20,
                      height: 20,
                    ),
                  ),
                ),
              ],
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
          const SizedBox(height: AppSpacing.md3),
          _InfoRow(
            label: 'Lampiran',
            child: hasAttachment
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => _showImagePreview(context, attachmentUrl),
                      borderRadius: BorderRadius.circular(AppRadius.md3),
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
                                attachmentUrl,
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
                  )
                : Text(
                    '-',
                    style: AppTypography.bodySmRegular.copyWith(
                      color: AppColors.black0A0A,
                    ),
                  ),
          ),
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

