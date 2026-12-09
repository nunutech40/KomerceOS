import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:komtim_partner/common/global/bloc/superapp_profile/superapp_profile_bloc.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/common/global/router/app_router.dart';
import 'package:komtim_partner/common/global/router/router_utils.dart';
import 'package:komtim_partner/core/domain/entities/ticket_list_model.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/bloc/kendala_filter_bloc.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/bloc/kendala_list_bloc.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/bloc/kendala_summary_bloc.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/view/detail_kendala_page.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_filter_bottom_sheet.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_shimmer.dart';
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
  final ScrollController _scrollController = ScrollController();
  late KendalaViewMode _viewMode;
  bool _isRefreshing = false;
  String _searchQuery = '';
  bool _isSearchActive = false;
  KendalaFilterData _activeFilter = const KendalaFilterData();
  KendalaTicketStatus? _selectedSummaryStatus;

  @override
  void initState() {
    super.initState();
    _viewMode = widget.initialMode;
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<KendalaSummaryBloc>().add(const FetchKendalaSummaryEvent());
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<KendalaListBloc>().add(const LoadMoreKendalaListEvent());
    }
  }

  int? _statusToApi(KendalaTicketStatus? status) {
    switch (status) {
      case KendalaTicketStatus.perluDitindaklanjuti:
        return 0;
      case KendalaTicketStatus.belumDiproses:
        return 1;
      case KendalaTicketStatus.sedangDiproses:
        return 2;
      case KendalaTicketStatus.selesai:
        return 3;
      case KendalaTicketStatus.batal:
        return 4;
      case null:
        return null;
    }
  }

  KendalaTicketStatus _statusFromApi(int? statusCode) {
    switch (statusCode) {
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

  DateTime _parseDate(String raw) {
    final parsed = DateTime.tryParse(raw.trim());
    return parsed?.toLocal() ?? DateTime.now();
  }

  String _formatTicketDate(String raw) {
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    return DateFormat('dd MMM yyyy, HH.mm', 'id_ID').format(parsed.toLocal());
  }

  KendalaTicketItem _mapToCardItem(TicketItemModel item) {
    return KendalaTicketItem(
      ticketId: item.id,
      ticketCode: item.ticketNo,
      receiptNumber: item.noResi,
      courierName: item.shipping,
      status: _statusFromApi(item.ticketStatus),
      ticketType: item.name,
      customerName: item.customerName,
      createdAt: _formatTicketDate(item.dateCreated),
      createdDate: _parseDate(item.dateCreated),
      soldBy: item.trackingSalesName ?? item.adminCs,
    );
  }

  String? _formatApiDate(DateTime? date) {
    if (date == null) return null;
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  TicketListParams _buildCurrentParams() {
    List<int>? statuses;
    if (_activeFilter.selectedTicketStatuses.isNotEmpty) {
      statuses = _activeFilter.selectedTicketStatuses
          .map(_statusToApi)
          .whereType<int>()
          .toList();
    } else if (!_isSearchActive &&
        !_activeFilter.hasActiveFilter &&
        _selectedSummaryStatus != null) {
      final summaryStatus = _statusToApi(_selectedSummaryStatus);
      if (summaryStatus != null) {
        statuses = [summaryStatus];
      }
    }

    final shipping = _activeFilter.selectedCouriers.isNotEmpty
        ? _activeFilter.selectedCouriers.map((e) => e.shippingName).join(',')
        : null;
    final ticketTypeIds = _activeFilter.selectedTicketTypes.isNotEmpty
        ? _activeFilter.selectedTicketTypes.map((e) => e.id).toList()
        : null;

    final query = _searchQuery.trim();
    final hasSearch = _isSearchActive && query.isNotEmpty;

    final soldBy =
        (_shouldShowSoldByFilter && _activeFilter.selectedSoldBy.isNotEmpty)
            ? _activeFilter.selectedSoldBy.map((e) => e.id).join(',')
            : null;

    return TicketListParams(
      ticketStatuses: statuses,
      shipping: shipping,
      ticketTypeIds: ticketTypeIds,
      startDate: _formatApiDate(_activeFilter.startDate),
      endDate: _formatApiDate(_activeFilter.endDate),
      searchType: hasSearch ? 'no_resi' : null,
      search: hasSearch ? query : null,
      soldBy: soldBy,
    );
  }

  void _fetchList() {
    context.read<KendalaListBloc>().add(
          FetchKendalaListEvent(params: _buildCurrentParams()),
        );
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    context.read<KendalaSummaryBloc>().add(const FetchKendalaSummaryEvent());
    _fetchList();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _isRefreshing = false;
      _viewMode = KendalaViewMode.loaded;
    });
  }

  void _onSearchChanged(String value) {
    final wasSearchActive = _isSearchActive;
    setState(() {
      _searchQuery = value;
      if (value.trim().isEmpty) {
        _isSearchActive = false;
      }
    });
    if (wasSearchActive && value.trim().isEmpty) {
      _fetchList();
    }
  }

  void _onSearchSubmitted(String value) {
    final trimmed = value.trim();
    final wasSearchActive = _isSearchActive;
    setState(() {
      _searchQuery = trimmed;
      _isSearchActive = trimmed.isNotEmpty;
    });
    if (_isSearchActive || wasSearchActive) {
      _fetchList();
    }
  }

  void _clearSearch() {
    final wasSearchActive = _isSearchActive;
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _isSearchActive = false;
    });
    if (wasSearchActive) {
      _fetchList();
    }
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
    final filterBloc = context.read<KendalaFilterBloc>();
    if (filterBloc.state.status == KendalaFilterStatus.initial ||
        filterBloc.state.status == KendalaFilterStatus.error ||
        filterBloc.state.shipments.isEmpty ||
        filterBloc.state.ticketTypes.isEmpty ||
        (_shouldShowSoldByFilter &&
            filterBloc.state.customerServices.isEmpty)) {
      filterBloc.add(FetchKendalaFilterOptionsEvent(
        includeCustomerServices: _shouldShowSoldByFilter,
      ));
    }

    final result = await KendalaFilterBottomSheet.show(
      context,
      initialFilter: _activeFilter,
      filterBloc: filterBloc,
      courierOptions: filterBloc.state.shipments,
      ticketTypeOptions: filterBloc.state.ticketTypes,
      soldByOptions: filterBloc.state.customerServices,
      showSoldBy: _shouldShowSoldByFilter,
    );
    if (result != null && mounted) {
      setState(() => _activeFilter = result);
      _fetchList();
    }
  }

  void _resetActiveFilter() {
    setState(() => _activeFilter = const KendalaFilterData());
    _fetchList();
  }

  Future<void> _showErrorBottomSheet() {
    return DsBottomSheet.show<void>(
      context: context,
      title: 'Oops, Terjadi Kesalahan',
      description:
          'Terjadi kendala saat mengambil data. Silakan muat ulang halaman untuk mencoba kembali.',
      image: const DsAppImage(
        source: 'assets/images/superapp/setting/bank_account_empty.svg',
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
        child: BlocBuilder<KendalaListBloc, KendalaListState>(
          builder: (context, listState) {
            final isLoadedEmpty = _viewMode == KendalaViewMode.loaded &&
                listState.status == KendalaListStatus.loaded &&
                listState.items.isEmpty;
            final isSearchEmpty = isLoadedEmpty && _isSearchActive;
            final isFilterEmpty =
                isLoadedEmpty && !_isSearchActive && _activeFilter.hasActiveFilter;
            final isFullScreenEmpty = isLoadedEmpty &&
                !_isSearchActive &&
                !_activeFilter.hasActiveFilter &&
                _selectedSummaryStatus == null;

            if (isSearchEmpty) {
              return _buildCenteredFullScreenState(
                const DsEmptyState(
                  imagePath:
                      'assets/images/superapp/setting/illustration_profile_save_confirmation.svg',
                  title: 'Tidak ada hasil ditemukan',
                  description:
                      'Tidak ada hasil untuk nomor resi yang kamu cari.',
                ),
              );
            }

            if (isFilterEmpty) {
              return _buildCenteredFullScreenState(
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const DsEmptyState(
                      imagePath:
                          'assets/images/superapp/setting/bank_account_empty.svg',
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
                enableRefresh: false,
              );
            }

            if (isFullScreenEmpty) {
              return _buildCenteredFullScreenState(
                const DsEmptyState(
                  imagePath:
                      'assets/images/superapp/setting/bank_account_empty.svg',
                  title: 'Tidak ada data kendala',
                  description: 'Saat ini belum ada data kendala di akun kamu',
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                Expanded(
                  child: _buildBody(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCenteredFullScreenState(
    Widget content, {
    bool enableRefresh = true,
  }) {
    final centeredContent = enableRefresh
        ? RefreshIndicator(
            color: AppColors.primaryBase,
            edgeOffset: 136,
            onRefresh: _handleRefresh,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(child: content),
                ),
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Center(child: content),
          );

    return Stack(
      children: [
        Positioned.fill(child: centeredContent),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _buildHeader(),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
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
              imagePath: 'assets/images/superapp/setting/bank_account_empty.svg',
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
                imagePath: 'assets/images/superapp/setting/bank_account_empty.svg',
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
        final isFiltering = _activeFilter.hasActiveFilter;

        return BlocListener<KendalaListBloc, KendalaListState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == KendalaListStatus.error &&
              (_isSearchActive || _activeFilter.hasActiveFilter),
          listener: (context, state) {
            _showErrorBottomSheet();
          },
          child: BlocBuilder<KendalaSummaryBloc, KendalaSummaryState>(
            builder: (context, summaryState) {
              return BlocBuilder<KendalaListBloc, KendalaListState>(
                builder: (context, listState) {
                  final summary = summaryState.data;
                  final summaryTotal = summary?.totalTickets ?? 0;
                  final tickets =
                      listState.items.map(_mapToCardItem).toList();
                  final isInitialLoading =
                      listState.status == KendalaListStatus.initial ||
                          listState.status == KendalaListStatus.loading;
                  final isSummaryInitialLoading = (summary == null &&
                          (summaryState.status ==
                                  KendalaSummaryStatus.initial ||
                              summaryState.status ==
                                  KendalaSummaryStatus.loading)) ||
                      (isInitialLoading && summaryTotal == 0);
                  final isListError =
                      listState.status == KendalaListStatus.error &&
                          listState.items.isEmpty;

                if (isListError) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: AppSpacing.lg),
                        const DsEmptyState(
                          imagePath: 'assets/images/superapp/setting/bank_account_empty.svg',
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
                }

                if (_isSearchActive &&
                    listState.status == KendalaListStatus.loaded &&
                    tickets.isEmpty) {
                  return const SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: SizedBox(
                      height: 460,
                      child: DsEmptyState(
                        imagePath: 'assets/images/superapp/setting/bank_account_empty.svg',
                        title: 'Tidak ada hasil ditemukan',
                        description:
                            'Tidak ada hasil untuk nomor resi yang kamu cari.',
                      ),
                    ),
                  );
                }

                if (isFiltering &&
                    listState.status == KendalaListStatus.loaded &&
                    tickets.isEmpty) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: AppSpacing.lg),
                        const DsEmptyState(
                          imagePath: 'assets/images/superapp/setting/bank_account_empty.svg',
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

                final listTotalBadge =
                    listState.status == KendalaListStatus.loaded
                        ? listState.total
                        : summaryTotal;
                final isListEmpty =
                    !isInitialLoading && !isListError && tickets.isEmpty;

                if (isListEmpty && _selectedSummaryStatus == null) {
                  return RefreshIndicator(
                    color: AppColors.primaryBase,
                    onRefresh: _handleRefresh,
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: const Center(
                            child: DsEmptyState(
                              imagePath:
                                  'assets/images/superapp/setting/bank_account_empty.svg',
                              title: 'Tidak ada data kendala',
                              description:
                                  'Saat ini belum ada data kendala di akun kamu',
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                final showSummary = !_isSearchActive &&
                    !isFiltering &&
                    !(isListEmpty && _selectedSummaryStatus == null);
                final showListHeader =
                    !_isSearchActive && !isInitialLoading && tickets.isNotEmpty;

                return RefreshIndicator(
                  color: AppColors.primaryBase,
                  onRefresh: _handleRefresh,
                  child: ListView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.lg,
                    ),
                    children: [
                      if (showSummary) ...[
                        if (isSummaryInitialLoading)
                          const KendalaSummaryShimmer()
                        else
                          KendalaSummaryCard(
                            totalTickets: summaryTotal,
                            perluDitindaklanjutiCount:
                                summary?.perluTindakLanjut ?? 0,
                            belumDiprosesCount: summary?.belumDiproses ?? 0,
                            sedangDiprosesCount: summary?.sedangDiproses ?? 0,
                            selesaiCount: summary?.selesaiCount ?? 0,
                            selectedStatus: _selectedSummaryStatus,
                            onTotalTap: () {
                              setState(() => _selectedSummaryStatus = null);
                              _fetchList();
                            },
                            onStatusTap: (status) {
                              final nextStatus =
                                  _selectedSummaryStatus == status
                                      ? null
                                      : status;
                              setState(
                                  () => _selectedSummaryStatus = nextStatus);
                              _fetchList();
                            },
                          ),
                        const SizedBox(height: AppSpacing.lg3),
                      ],
                      if (isInitialLoading && !_isSearchActive) ...[
                        const KendalaListHeaderShimmer(),
                        const SizedBox(height: AppSpacing.md3),
                      ],
                      if (showListHeader) ...[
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
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                              ),
                              child: Text(
                                '$listTotalBadge Tiket Kendala',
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
                      if (isInitialLoading)
                        const KendalaTicketListShimmer()
                      else if (isListError)
                        Column(
                          children: [
                            const DsEmptyState(
                              imagePath:
                                  'assets/images/superapp/setting/bank_account_empty.svg',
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
                        )
                      else if (tickets.isEmpty)
                        const DsEmptyState(
                          imagePath:
                              'assets/images/superapp/setting/bank_account_empty.svg',
                          title: 'Tidak ada data kendala',
                          description:
                              'Saat ini belum ada data kendala di akun kamu',
                        )
                      else ...[
                        ...tickets.map(
                          (ticket) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md3,
                            ),
                            child: KendalaTicketCard(
                              ticket: ticket,
                              onDetailTap: () {
                                AppRouter.router.pushNamed(
                                  PAGES.detailKendala.screenName,
                                  extra: KendalaDetailRouteArgs(
                                    ticketId: ticket.ticketId ?? 0,
                                    awb: ticket.receiptNumber,
                                    createdAt: ticket.createdAt,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        if (listState.isLoadingMore)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryBase,
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
        );
    }
  }
}
