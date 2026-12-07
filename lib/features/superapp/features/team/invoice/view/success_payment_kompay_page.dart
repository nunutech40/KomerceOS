import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:komtim_partner/common/global/design_system/app_colors.dart';
import 'package:komtim_partner/common/global/router/app_router.dart';
import 'package:komtim_partner/common/global/router/router_utils.dart';
import 'package:komtim_partner/common/global/widgets/custom_button.dart';
import 'package:komtim_partner/common/global/widgets/custom_outline_button.dart';
import 'package:komtim_partner/common/styles.dart';
import 'package:komtim_partner/features/superapp/features/team/invoice/bloc/invoice_report_summary_bloc.dart';

class SuccessPaymentKompayPage extends StatefulWidget {
  final String? invoiceId;
  final String? status;
  const SuccessPaymentKompayPage(
      {super.key, required this.invoiceId, required this.status});

  @override
  State<SuccessPaymentKompayPage> createState() =>
      _SuccessPaymentKompyPageState();
}

class _SuccessPaymentKompyPageState extends State<SuccessPaymentKompayPage> {
  @override
  void initState() {
    super.initState();
    setupData();
  }

  void setupData() {}

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Pop sampai halaman utama (home)
        Navigator.popUntil(
            context,
            (route) =>
                route.settings.name == PAGES.main.screenName || route.isFirst);
        return false;
      },
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: LayoutBuilder(builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      RichText(
                        textAlign: TextAlign.center,
                        text: const TextSpan(
                          style: TextStyle(color: Colors.black),
                          children: [
                            TextSpan(
                                text: 'Pembayaran Berhasil',
                                style: AppTypography.semiBold20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      SvgPicture.asset(
                        'assets/images/team/success_payment.svg',
                      ),
                      const SizedBox(height: 32),
                      RichText(
                        textAlign: TextAlign.center,
                        text: const TextSpan(
                          style: TextStyle(color: Colors.black),
                          children: [],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(top: 16.0, left: 24.0, right: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: double.infinity,
                child: CustomOutlineButton(
                  text: 'Lihat Riwayat Pembayaran',
                  onPressed: () {
                    // Pop sampai halaman invoice new (list invoice).
                    Navigator.popUntil(
                        context,
                        (route) =>
                            route.settings.name ==
                                PAGES.invoiceNew.screenName ||
                            route.isFirst);
                  },
                  color: inActiveGray,
                  textColor: AppColors.alwaysBlack,
                ),
              ),
              const SizedBox(height: 11.0),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Ringkasan Pembayaran',
                  onPressed: () {
                    final invoiceId = widget.invoiceId;
                    if (invoiceId != null && invoiceId.isNotEmpty) {
                      context
                          .read<InvoiceDetailBloc>()
                          .add(InvoviceDetailPageDidload(invoiceId));
                    }
                    // Pop sampai halaman detail invoice.
                    Navigator.popUntil(
                        context,
                        (route) =>
                            route.settings.name ==
                                PAGES.invoiceReportSummary.screenName ||
                            route.isFirst);
                  },
                  isActive: true,
                ),
              ),
              const SizedBox(height: 20.0),
            ],
          ),
        ),
      ),
    );
  }
}
