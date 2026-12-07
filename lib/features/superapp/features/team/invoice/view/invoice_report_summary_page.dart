import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/common/global/mixin/handling_error_page.dart';
import 'package:komtim_partner/common/global/router/router_utils.dart';
import 'package:komtim_partner/common/string.dart';
import 'package:komtim_partner/common/utils/loading/loading_overlay.dart';
import 'package:komtim_partner/features/superapp/features/team/invoice/bloc/invoice_report_summary_bloc.dart';
import 'package:komtim_partner/features/superapp/features/team/invoice/widget/card_report_invoice.dart';

import '../../../../../../common/enum_status.dart';
import '../../../../../../common/global/router/app_router.dart';
import '../../../../../../common/utils/loading/shimmer_placeholder_invoice_list.dart';

// ignore: must_be_immutable
class InvoiceReportSummaryPage extends StatefulWidget {
  final String invoiceId;
  String xenditUrl;
  String? statusAccount;
  String? from;
  InvoiceReportSummaryPage(
      {Key? key,
      required this.invoiceId,
      required this.xenditUrl,
      this.statusAccount,
      this.from})
      : super(key: key);

  @override
  State<InvoiceReportSummaryPage> createState() =>
      _InvoiceReportSummaryPageState();
}

class _InvoiceReportSummaryPageState extends State<InvoiceReportSummaryPage>
    with ErrorHandlingMixin {
  var _bloc;
  @override
  void initState() {
    super.initState();
    _initializeBloc();
    _bloc.add(InvoviceDetailPageDidload(widget.invoiceId));
  }

  void _initializeBloc() {
    _bloc = context.read<InvoiceDetailBloc>();
  }

  void _reloadOnReturn(Future<Object?> navigation) {
    navigation.then((_) {
      if (!mounted) return;
      _bloc.add(InvoviceDetailPageDidload(widget.invoiceId));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFFDF0F1),
          extendBodyBehindAppBar: true,
          appBar: const DsAppBar(
            title: Strings.label_detail_invoice_payment,
            backgroundColor: Colors.transparent,
            containerLeadingColor: AppColors.alwaysWhite,
            textColor: AppColors.alwaysBlack,
            iconColor: AppColors.alwaysBlack,
          ),
          body: Stack(
            children: [
              // Background image - behind everything
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 280,
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image:
                              AssetImage('assets/images/team/bg_invoice.png'),
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),
                    // Gradient fade from image to background
                    Container(
                      width: double.infinity,
                      height: 40,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFFDF0F1),
                            Color(0xFFFDF0F1),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Content on top of background
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: BlocBuilder<InvoiceDetailBloc, InvoiceDetailState>(
                    builder: (context, state) =>
                        _buildContentBasedOnState(state),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar:
              BlocConsumer<InvoiceDetailBloc, InvoiceDetailState>(
            listener: (context, state) {
              if (state.operation == 'evaluation') {
                if (state.statusEvaluation == RequestStatus.success) {
                  // is_evaluated: true → Lanjut bayar (navigasi ke payment method)
                  _reloadOnReturn(
                    AppRouter.router.pushNamed(PAGES.paymentmethod.screenName,
                        queryParameters: {
                          'id': [state.invoiceDetail?.invoiceCode],
                          'xenditUrl': [state.invoiceDetail?.xenditPaymentUrl]
                        }),
                  );
                } else if (state.statusEvaluation == RequestStatus.empty) {
                  // is_evaluated: false → Belum rating, navigasi ke form rating
                  if (widget.statusAccount == "off") {
                    // Kecuali akun off, biarkan masuk ke payment
                    _reloadOnReturn(
                      AppRouter.router.pushNamed(PAGES.paymentmethod.screenName,
                          queryParameters: {
                            'id': [state.invoiceDetail?.invoiceCode],
                            'xenditUrl': [state.invoiceDetail?.xenditPaymentUrl]
                          }),
                    );
                  } else {
                    _reloadOnReturn(
                      AppRouter.router.pushNamed(
                        PAGES.rateTalentNotifPage.screenName,
                        queryParameters: {
                          'xenditUrl': [state.invoiceDetail?.xenditPaymentUrl],
                          'invoiceId': [
                            ((state.invoiceDetail?.invoiceId).toString())
                          ],
                          'invoiceCode': [state.invoiceDetail?.invoiceCode]
                        },
                      ),
                    );
                  }
                } else if (state.statusEvaluation == RequestStatus.failure) {
                  handleFailureState(context, state, state.message);
                }
              }
            },
            builder: (context, state) {
              if (state.invoiceDetail?.transactionStatus == "unpaid") {
                return _buildUnpaidBottomBar(state);
              }
              if (state.invoiceDetail?.transactionStatus == "canceled" ||
                  state.invoiceDetail?.transactionStatus == "paid" ||
                  state.invoiceDetail?.transactionStatus == "expired") {
                return _buildPaidExpiredBottomBar(state);
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        BlocBuilder<InvoiceDetailBloc, InvoiceDetailState>(
          builder: (context, state) {
            if (state.isDownloading) {
              return const LoadingOverlay();
            }
            return const SizedBox
                .shrink(); // return an empty container when not loading
          },
        ),
      ],
    );
  }

  /// Bottom bar for unpaid invoices - matches the design mockup
  Widget _buildUnpaidBottomBar(InvoiceDetailState state) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.transparent,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Download button - outlined style with icon
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: state.isDownloading
                    ? null
                    : () {
                        context
                            .read<InvoiceDetailBloc>()
                            .add(InvoiceDownloadFile(widget.invoiceId));
                      },
                icon: state.isDownloading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.black87),
                        ),
                      )
                    : const Icon(
                        Icons.file_download_outlined,
                        size: 20,
                        color: Colors.black87,
                      ),
                label: Text(
                  Strings.label_download_payment,
                  style: AppTypography.headingXxs.copyWith(
                    color: Colors.black87,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1.0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // Continue payment button - solid orange rounded using DsButton
            DsButton(
              text: Strings.label_continue_payment,
              onPressed: () async {
                await _bloc.add(CheckEvalutionEvent(
                    state.invoiceDetail?.invoiceId.toString() ?? ""));
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom bar for paid/expired/canceled invoices
  Widget _buildPaidExpiredBottomBar(InvoiceDetailState state) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Download button - solid orange using DsButton
            DsButton(
              text: Strings.label_download_payment,
              leftIcon: const Icon(
                Icons.file_download_outlined,
                size: 20,
                color: Colors.white,
              ),
              state: state.isDownloading
                  ? DsButtonState.loading
                  : DsButtonState.enabled,
              onPressed: () {
                context
                    .read<InvoiceDetailBloc>()
                    .add(InvoiceDownloadFile(widget.invoiceId));
              },
            ),
            const SizedBox(height: AppSpacing.md),
            // Back button - outlined style
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  AppRouter.router.pop();
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1.0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  backgroundColor: Colors.white,
                ),
                child: Text(
                  'Kembali',
                  style: AppTypography.labelLg.copyWith(
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

// A separate method to decide the widget based on the state
  Widget _buildContentBasedOnState(InvoiceDetailState state) {
    return state.status == RequestStatus.loading &&
            state.operation == 'getInvoiceDetail'
        ? const Padding(
            padding: EdgeInsets.all(24.0),
            child: ShimmerPlaceholderInvoiceList(),
          )
        : (state.invoiceDetail != null
            ? SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: 24.0,
                  right: 24.0,
                  bottom: 24.0,
                ),
                child: CardReportInvoice(invoiceDetail: state.invoiceDetail),
              )
            : Container()); // Fallback if none of the conditions are met
  }
}
