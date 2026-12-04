import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:komtim_partner/common/global/bloc/superapp_profile/superapp_profile_bloc.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/common/global/router/app_router.dart';
import 'package:komtim_partner/common/global/router/router_utils.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/view/detail_kendala_page.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_filter_bottom_sheet.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_status_badge.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_summary_card.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_ticket_card.dart';

enum KendalaViewMode {
  loaded,
  empty,
  error,
}

class KendalaPage extends StatefulWidget {
  const KendalaPage({
    super.key,
    this.initialMode = KendalaViewMode.loaded,
    this.showSoldByFilter,
  });

  final KendalaViewMode initialMode;
  final bool? showSoldByFilter;

  @override
  State<KendalaPage> createState() => _KendalaPageState();
}

class _KendalaPageState extends State<KendalaPage> {
  final TextEditingController _searchController = TextEditingController();
  late KendalaViewMode _viewMode;
  bool _isRefreshing = false;
  String _searchQuery = '';
  bool _isSearchActive = false;
  KendalaFilterData _activeFilter = const KendalaFilterData();
  KendalaTicketStatus? _selectedSummaryStatus;

  static final List<KendalaTicketItem> _dummyTickets = [
    KendalaTicketItem(
      ticketCode: 'TIC456009098',
      receiptNumber: 'JP45678KJP',
      courierName: 'J&T Express',
      status: KendalaTicketStatus.perluDitindaklanjuti,
      ticketType: 'Paket Rusak',
      customerName: 'Riyadi Abednego',
      createdAt: '18 Mei 2026, 10.54',
      createdDate: DateTime(2026, 5, 18),
      soldBy: 'Johnathan Schroeder',
    ),
    KendalaTicketItem(
      ticketCode: 'TIC456789098',
      receiptNumber: 'JP99887KJP',
      courierName: 'JNE Express',
      status: KendalaTicketStatus.belumDiproses,
      ticketType: 'Permintaan Pengiriman Ulang',
      customerName: 'Ahlan Wa Sahlan',
      createdAt: '17 Mei 2026, 13.24',
      createdDate: DateTime(2026, 5, 17),
      soldBy: 'Calvin Gutkowski',
    ),
    KendalaTicketItem(
      ticketCode: 'TIC450789098',
      receiptNumber: 'JP11223KJP',
      courierName: 'ID Express',
      status: KendalaTicketStatus.sedangDiproses,
      ticketType: 'Perubahan Alamat Pelanggan',
      customerName: 'Siti Aminah',
      createdAt: '16 Mei 2026, 09.15',
      createdDate: DateTime(2026, 5, 16),
      soldBy: 'Alonzo Hahn',
    ),
    KendalaTicketItem(
      ticketCode: 'TIC450998877',
      receiptNumber: 'JP77665KJP',
      courierName: 'SAP Express',
      status: KendalaTicketStatus.selesai,
      ticketType: 'Paket Hilang',
      customerName: 'Budi Santoso',
      createdAt: '15 Mei 2026, 14.20',
      createdDate: DateTime(2026, 5, 15),
      soldBy: 'Johnathan Schroeder',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _viewMode = widget.initialMode;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      _isRefreshing = false;
      _viewMode = KendalaViewMode.loaded;
    });
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      if (value.trim().isEmpty) {
        _isSearchActive = false;
      }
    });
  }

  void _onSearchSubmitted(String value) {
    final trimmed = value.trim();
    setState(() {
      _searchQuery = trimmed;
      _isSearchActive = trimmed.isNotEmpty;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _isSearchActive = false;
    });
  }

  bool get _shouldShowSoldByFilter {
    if (widget.showSoldByFilter != null) return widget.showSoldByFilter!;
    return context
            .read<SuperappProfileBloc>()
            .state
            .displayProfile
            ?.partnerIsTrackingSales ==
        true;
  }

  Future<void> _openFilterSheet() async {
    final result = await KendalaFilterBottomSheet.show(
      context,
      initialFilter: _activeFilter,
      showSoldBy: _shouldShowSoldByFilter,
    );
    if (result != null && mounted) {
      setState(() => _activeFilter = result);
    }
  }

  void _resetActiveFilter() {
    setState(() => _activeFilter = const KendalaFilterData());
  }

  List<KendalaTicketItem> get _filteredTickets {
    final query = _searchQuery.trim().toLowerCase();
    return _dummyTickets.where((ticket) {
      if (_isSearchActive && query.isNotEmpty) {
        final matchesSearch =
            ticket.receiptNumber.toLowerCase().contains(query) ||
                ticket.ticketCode.toLowerCase().contains(query);
        if (!matchesSearch) return false;
      }

      if (_activeFilter.selectedCouriers.isNotEmpty &&
          !_activeFilter.selectedCouriers.contains(ticket.courierName)) {
        return false;
      }

      if (_activeFilter.selectedTicketTypes.isNotEmpty &&
          !_activeFilter.selectedTicketTypes.contains(ticket.ticketType)) {
        return false;
      }

      if (_activeFilter.selectedTicketStatuses.isNotEmpty &&
          !_activeFilter.selectedTicketStatuses.contains(ticket.status)) {
        return false;
      }

      if (_activeFilter.startDate != null) {
        final start = DateTime(
          _activeFilter.startDate!.year,
          _activeFilter.startDate!.month,
          _activeFilter.startDate!.day,
        );
        if (ticket.createdDate.isBefore(start)) return false;
      }

      if (_activeFilter.endDate != null) {
        final end = DateTime(
          _activeFilter.endDate!.year,
          _activeFilter.endDate!.month,
          _activeFilter.endDate!.day,
          23,
          59,
          59,
        );
        if (ticket.createdDate.isAfter(end)) return false;
      }

      if (_shouldShowSoldByFilter &&
          _activeFilter.selectedSoldBy.isNotEmpty &&
          !_activeFilter.selectedSoldBy.contains(ticket.soldBy)) {
        return false;
      }

      if (!_isSearchActive &&
          !_activeFilter.hasActiveFilter &&
          _selectedSummaryStatus != null &&
          ticket.status != _selectedSummaryStatus) {
        return false;
      }

      return true;
    }).toList();
  }

  // Siap dipanggil saat fetch/search API mengalami error.
  // ignore: unused_element
  Future<void> _showErrorBottomSheet() {
    return DsBottomSheet.show<void>(
      context: context,
      title: 'Oops, Terjadi Kesalahan',
      description:
          'Terjadi kendala saat mengambil data. Silakan muat ulang halaman untuk mencoba kembali.',
      image: const DsAppImage(
        source: 'assets/images/team/empty_state_feed.svg',
        width: 180,
        height: 180,
      ),
      secondaryButtonText: 'Kembali',
      secondaryButtonColor: AppColors.errorBase,
      onSecondaryPressed: () => Navigator.of(context).pop(),
      primaryButtonText: 'Coba Lagi',
      onPrimaryPressed: () {
        Navigator.of(context).pop();
        _handleRefresh();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.alwaysWhite,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kendala',
                    style: AppTypography.headingSm.copyWith(
                      color: AppColors.black0A0A,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Daftar tiket kendala yang kamu ajukan.',
                    style: AppTypography.bodySmRegular.copyWith(
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: DsSearchField(
                          controller: _searchController,
                          hintText: 'Cari nomor resi...',
                          onChanged: _onSearchChanged,
                          onSubmitted: _onSearchSubmitted,
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: _clearSearch,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColors.grey600,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      DsSquareIconButton(
                        isActive: _activeFilter.hasActiveFilter,
                        customIcon: SvgPicture.asset(
                          'assets/images/superapp/ic_filter.svg',
                          width: 20,
                          height: 20,
                        ),
                        onTap: _openFilterSheet,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_viewMode) {
      case KendalaViewMode.empty:
        return const SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: SizedBox(
            height: 460,
            child: DsEmptyState(
              imagePath: 'assets/images/team/empty_state_feed.svg',
              title: 'Tidak ada data kendala',
              description: 'Saat ini belum ada data kendala di akun kamu',
            ),
          ),
        );

      case KendalaViewMode.error:
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.lg),
              const DsEmptyState(
                imagePath: 'assets/images/team/empty_state_feed.svg',
                title: 'Tidak ada data kendala',
                description:
                    'Saat ini belum ada data kendala di akun kamu, atau coba refresh halaman.',
              ),
              DsButton(
                text: 'Refresh',
                loadingText: 'Memproses refresh...',
                height: 44,
                borderRadius: AppRadius.md,
                state: _isRefreshing
                    ? DsButtonState.loading
                    : DsButtonState.enabled,
                onPressed: _handleRefresh,
              ),
            ],
          ),
        );

      case KendalaViewMode.loaded:
        final tickets = _filteredTickets;
        final isFiltering = _activeFilter.hasActiveFilter;

        if (_isSearchActive && tickets.isEmpty) {
          return const SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SizedBox(
              height: 460,
              child: DsEmptyState(
                imagePath: 'assets/images/team/empty_state_feed.svg',
                title: 'Tidak ada hasil ditemukan',
                description:
                    'Tidak ada hasil untuk nomor resi yang kamu cari.',
              ),
            ),
          );
        }

        if (isFiltering && tickets.isEmpty) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.lg),
                const DsEmptyState(
                  imagePath: 'assets/images/team/empty_state_feed.svg',
                  title: 'Tidak ada hasil ditemukan',
                  description:
                      'Tidak ada hasil sesuai filter yang diterapkan.',
                ),
                SizedBox(
                  width: 140,
                  child: DsButton(
                    text: 'Reset Filter',
                    height: 40,
                    borderRadius: AppRadius.md,
                    textStyle: AppTypography.bodySmSemiBold.copyWith(
                      color: AppColors.alwaysWhite,
                    ),
                    onPressed: _resetActiveFilter,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primaryBase,
          onRefresh: _handleRefresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            children: [
              if (!_isSearchActive && !isFiltering) ...[
                KendalaSummaryCard(
                  totalTickets: 20,
                  perluDitindaklanjutiCount: 10,
                  belumDiprosesCount: 5,
                  sedangDiprosesCount: 3,
                  selesaiCount: 2,
                  selectedStatus: _selectedSummaryStatus,
                  onTotalTap: () {
                    setState(() => _selectedSummaryStatus = null);
                  },
                  onStatusTap: (status) {
                    setState(() {
                      _selectedSummaryStatus =
                          _selectedSummaryStatus == status ? null : status;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.lg3),
              ],
              if (!_isSearchActive) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Daftar Tiket Kendala',
                        style: AppTypography.headingXs.copyWith(
                          color: AppColors.black0A0A,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md3,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBase,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        isFiltering
                            ? '${tickets.length} Tiket Kendala'
                            : '20 Tiket Kendala',
                        style: AppTypography.bodySmSemiBold.copyWith(
                          color: AppColors.alwaysWhite,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md3),
              ],
              ...tickets.map(
                (ticket) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md3),
                  child: KendalaTicketCard(
                    ticket: ticket,
                    onDetailTap: () {
                      AppRouter.router.pushNamed(
                        PAGES.detailKendala.screenName,
                        extra: KendalaDetailData(
                          ticketCode: ticket.ticketCode,
                          status: ticket.status,
                          createdAt: ticket.createdAt,
                          orderStatus: KendalaDetailData.dummy.orderStatus,
                          isRejected: false,
                          receiptNumber: ticket.receiptNumber,
                          courierName: ticket.courierName,
                          sellerName: KendalaDetailData.dummy.sellerName,
                          ticketType: ticket.ticketType,
                          customerName: ticket.customerName,
                          description: KendalaDetailData.dummy.description,
                          attachmentName:
                              KendalaDetailData.dummy.attachmentName,
                          transactionValue:
                              KendalaDetailData.dummy.transactionValue,
                          deliveryAttempts:
                              KendalaDetailData.dummy.deliveryAttempts,
                          holdDurationDays:
                              KendalaDetailData.dummy.holdDurationDays,
                          trackingSteps: KendalaDetailData.dummy.trackingSteps,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }
}
