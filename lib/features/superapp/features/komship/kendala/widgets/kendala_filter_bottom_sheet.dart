import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:komtim_partner/common/global/design_system/design_system.dart';
import 'package:komtim_partner/core/domain/entities/customer_service_model.dart';
import 'package:komtim_partner/core/domain/entities/shipment_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_type_model.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/bloc/kendala_filter_bloc.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_filter_shimmer.dart';
import 'package:komtim_partner/features/superapp/features/komship/kendala/widgets/kendala_status_badge.dart';

class KendalaFilterData {
  const KendalaFilterData({
    this.selectedCouriers = const {},
    this.selectedTicketTypes = const {},
    this.selectedTicketStatuses = const {},
    this.startDate,
    this.endDate,
    this.selectedSoldBy = const {},
  });

  final Set<ShipmentModel> selectedCouriers;
  final Set<TicketTypeModel> selectedTicketTypes;
  final Set<KendalaTicketStatus> selectedTicketStatuses;
  final DateTime? startDate;
  final DateTime? endDate;
  final Set<CustomerServiceModel> selectedSoldBy;

  bool get hasActiveFilter =>
      selectedCouriers.isNotEmpty ||
      selectedTicketTypes.isNotEmpty ||
      selectedTicketStatuses.isNotEmpty ||
      startDate != null ||
      endDate != null ||
      selectedSoldBy.isNotEmpty;

  KendalaFilterData copyWith({
    Set<ShipmentModel>? selectedCouriers,
    Set<TicketTypeModel>? selectedTicketTypes,
    Set<KendalaTicketStatus>? selectedTicketStatuses,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? endDate,
    bool clearEndDate = false,
    Set<CustomerServiceModel>? selectedSoldBy,
  }) {
    return KendalaFilterData(
      selectedCouriers: selectedCouriers ?? this.selectedCouriers,
      selectedTicketTypes: selectedTicketTypes ?? this.selectedTicketTypes,
      selectedTicketStatuses:
          selectedTicketStatuses ?? this.selectedTicketStatuses,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      selectedSoldBy: selectedSoldBy ?? this.selectedSoldBy,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is KendalaFilterData &&
        _setEquals(other.selectedCouriers, selectedCouriers) &&
        _setEquals(other.selectedTicketTypes, selectedTicketTypes) &&
        _setEquals(other.selectedTicketStatuses, selectedTicketStatuses) &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        _setEquals(other.selectedSoldBy, selectedSoldBy);
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(selectedCouriers),
        Object.hashAll(selectedTicketTypes),
        Object.hashAll(selectedTicketStatuses),
        startDate,
        endDate,
        Object.hashAll(selectedSoldBy),
      );
}

bool _setEquals<T>(Set<T> a, Set<T> b) {
  if (a.length != b.length) return false;
  return a.containsAll(b);
}

enum _ExpandedFilterSection {
  courier,
  ticketType,
  ticketStatus,
  soldBy,
}

class KendalaFilterBottomSheet extends StatefulWidget {
  const KendalaFilterBottomSheet({
    super.key,
    required this.initialFilter,
    this.courierOptions = const [],
    this.ticketTypeOptions = const [],
    this.soldByOptions = const [],
    this.showSoldBy = true,
  });

  final KendalaFilterData initialFilter;
  final List<ShipmentModel> courierOptions;
  final List<TicketTypeModel> ticketTypeOptions;
  final List<CustomerServiceModel> soldByOptions;
  final bool showSoldBy;

  static Future<KendalaFilterData?> show(
    BuildContext context, {
    required KendalaFilterData initialFilter,
    KendalaFilterBloc? filterBloc,
    List<ShipmentModel> courierOptions = const [],
    List<TicketTypeModel> ticketTypeOptions = const [],
    List<CustomerServiceModel> soldByOptions = const [],
    bool showSoldBy = true,
  }) {
    return showModalBottomSheet<KendalaFilterData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        final sheet = KendalaFilterBottomSheet(
          initialFilter: initialFilter,
          courierOptions: courierOptions,
          ticketTypeOptions: ticketTypeOptions,
          soldByOptions: soldByOptions,
          showSoldBy: showSoldBy,
        );
        if (filterBloc == null) return sheet;
        return BlocProvider<KendalaFilterBloc>.value(
          value: filterBloc,
          child: sheet,
        );
      },
    );
  }

  @override
  State<KendalaFilterBottomSheet> createState() =>
      _KendalaFilterBottomSheetState();
}

class _KendalaFilterBottomSheetState extends State<KendalaFilterBottomSheet> {
  late KendalaFilterData _draftFilter;
  final Set<_ExpandedFilterSection> _expandedSections = {};

  @override
  void initState() {
    super.initState();
    _draftFilter = widget.initialFilter;
  }

  void _toggleSection(_ExpandedFilterSection section) {
    setState(() {
      if (!_expandedSections.add(section)) {
        _expandedSections.remove(section);
      }
    });
  }

  void _toggleSoldByOption(CustomerServiceModel value) {
    final next = Set<CustomerServiceModel>.from(_draftFilter.selectedSoldBy);
    if (!next.add(value)) {
      next.remove(value);
    }
    setState(() {
      _draftFilter = _draftFilter.copyWith(selectedSoldBy: next);
    });
  }

  void _toggleCourierOption(ShipmentModel value) {
    final next = Set<ShipmentModel>.from(_draftFilter.selectedCouriers);
    if (!next.add(value)) {
      next.remove(value);
    }
    setState(() {
      _draftFilter = _draftFilter.copyWith(selectedCouriers: next);
    });
  }

  void _toggleTicketTypeOption(TicketTypeModel value) {
    final next = Set<TicketTypeModel>.from(_draftFilter.selectedTicketTypes);
    if (!next.add(value)) {
      next.remove(value);
    }
    setState(() {
      _draftFilter = _draftFilter.copyWith(selectedTicketTypes: next);
    });
  }

  void _toggleStatusOption(KendalaTicketStatus value) {
    final next = Set<KendalaTicketStatus>.from(
      _draftFilter.selectedTicketStatuses,
    );
    if (!next.add(value)) {
      next.remove(value);
    }
    setState(() {
      _draftFilter = _draftFilter.copyWith(selectedTicketStatuses: next);
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_draftFilter.startDate ?? now)
        : (_draftFilter.endDate ?? _draftFilter.startDate ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBase,
              onPrimary: AppColors.alwaysWhite,
              onSurface: AppColors.black0A0A,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        final shouldClearEnd =
            _draftFilter.endDate != null && picked.isAfter(_draftFilter.endDate!);
        _draftFilter = _draftFilter.copyWith(
          startDate: picked,
          clearEndDate: shouldClearEnd,
        );
      } else {
        _draftFilter = _draftFilter.copyWith(endDate: picked);
      }
    });
  }

  void _handleResetDraft() {
    setState(() {
      _draftFilter = const KendalaFilterData();
      _expandedSections.clear();
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'tgl/bln/thn';
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d/$m/$y';
  }

  String _courierDisplayText() {
    final count = _draftFilter.selectedCouriers.length;
    if (count == 0) return 'Semua';
    if (count == 1) return _draftFilter.selectedCouriers.first.shippingName;
    return '($count) Ekspedisi Terpilih';
  }

  String _ticketTypeDisplayText() {
    final count = _draftFilter.selectedTicketTypes.length;
    if (count == 0) return 'Semua';
    if (count == 1) return _draftFilter.selectedTicketTypes.first.name;
    return '($count) Jenis Tiket Terpilih';
  }

  String _ticketStatusDisplayText() {
    final count = _draftFilter.selectedTicketStatuses.length;
    if (count == 0) return 'Semua';
    if (count == 1) return _draftFilter.selectedTicketStatuses.first.label;
    return '($count) Status Tiket Terpilih';
  }

  String _soldByDisplayText() {
    final count = _draftFilter.selectedSoldBy.length;
    if (count == 0) return 'Pilih Customer Service';
    if (count == 1) return _draftFilter.selectedSoldBy.first.name;
    return '($count) Customer Service Terpilih';
  }

  @override
  Widget build(BuildContext context) {
    KendalaFilterState? filterState;
    try {
      filterState = context.watch<KendalaFilterBloc>().state;
    } catch (_) {
      filterState = null;
    }

    final courierOptions =
        (filterState != null && filterState.shipments.isNotEmpty)
            ? filterState.shipments
            : widget.courierOptions;
    final ticketTypeOptions =
        (filterState != null && filterState.ticketTypes.isNotEmpty)
            ? filterState.ticketTypes
            : widget.ticketTypeOptions;
    final soldByOptions =
        (filterState != null && filterState.customerServices.isNotEmpty)
            ? filterState.customerServices
            : widget.soldByOptions;
    final showSoldBy = filterState?.isTrackingSales ?? widget.showSoldBy;
    final isLoadingOptions = filterState?.status == KendalaFilterStatus.loading;
    final showOptionsShimmer = isLoadingOptions &&
        courierOptions.isEmpty &&
        ticketTypeOptions.isEmpty;

    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final canReset = _draftFilter.hasActiveFilter;
    final canApply =
        _draftFilter.hasActiveFilter || _draftFilter != widget.initialFilter;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgPopup,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border.all(color: AppColors.alwaysWhite, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                const SizedBox(width: 36),
                Expanded(
                  child: Text(
                    'Filter',
                    textAlign: TextAlign.center,
                    style: AppTypography.headingXs.copyWith(
                      color: AppColors.black0A0A,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(100),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.alwaysWhite,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.grey700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: showOptionsShimmer
                  ? const KendalaFilterShimmer()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                  Text(
                    'Pengiriman',
                    style: AppTypography.bodyMdSemiBold.copyWith(
                      color: AppColors.black0A0A,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _MultiSelectDropdownField<ShipmentModel>(
                    label: 'Ekspedisi',
                    displayText: _courierDisplayText(),
                    expandedHint: 'Pilih atau Cari Ekspedisi',
                    hasSelection: _draftFilter.selectedCouriers.isNotEmpty,
                    isExpanded: _expandedSections
                        .contains(_ExpandedFilterSection.courier),
                    options: courierOptions,
                    isSelected: (item) =>
                        _draftFilter.selectedCouriers.contains(item),
                    optionLabel: (item) => item.shippingName,
                    optionLeading: (item) =>
                        (item.imagePath != null && item.imagePath!.isNotEmpty)
                            ? DsAppImage(
                                source: item.imagePath!,
                                width: 24,
                                height: 18,
                                fit: BoxFit.contain,
                              )
                            : null,
                    onHeaderTap: () =>
                        _toggleSection(_ExpandedFilterSection.courier),
                    onOptionTap: _toggleCourierOption,
                  ),
                  const SizedBox(height: AppSpacing.md3),
                  _MultiSelectDropdownField<TicketTypeModel>(
                    label: 'Jenis Tiket',
                    displayText: _ticketTypeDisplayText(),
                    expandedHint: 'Pilih atau Cari Jenis Tiket',
                    hasSelection: _draftFilter.selectedTicketTypes.isNotEmpty,
                    isExpanded: _expandedSections
                        .contains(_ExpandedFilterSection.ticketType),
                    options: ticketTypeOptions,
                    isSelected: (item) =>
                        _draftFilter.selectedTicketTypes.contains(item),
                    optionLabel: (item) => item.name,
                    onHeaderTap: () =>
                        _toggleSection(_ExpandedFilterSection.ticketType),
                    onOptionTap: _toggleTicketTypeOption,
                  ),
                  const SizedBox(height: AppSpacing.md3),
                  _MultiSelectDropdownField<KendalaTicketStatus>(
                    label: 'Status Tiket',
                    displayText: _ticketStatusDisplayText(),
                    expandedHint: 'Pilih atau Cari Status Tiket',
                    hasSelection:
                        _draftFilter.selectedTicketStatuses.isNotEmpty,
                    isExpanded: _expandedSections
                        .contains(_ExpandedFilterSection.ticketStatus),
                    options: KendalaTicketStatus.values,
                    isSelected: (item) =>
                        _draftFilter.selectedTicketStatuses.contains(item),
                    optionLabel: (item) => item.label,
                    onHeaderTap: () =>
                        _toggleSection(_ExpandedFilterSection.ticketStatus),
                    onOptionTap: _toggleStatusOption,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Waktu',
                    style: AppTypography.bodyMdSemiBold.copyWith(
                      color: AppColors.black0A0A,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _DatePickerBox(
                          label: 'Mulai dari',
                          valueText: _formatDate(_draftFilter.startDate),
                          hasValue: _draftFilter.startDate != null,
                          onTap: () => _pickDate(isStart: true),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _DatePickerBox(
                          label: 'Sampai dengan',
                          valueText: _formatDate(_draftFilter.endDate),
                          hasValue: _draftFilter.endDate != null,
                          onTap: () => _pickDate(isStart: false),
                        ),
                      ),
                    ],
                  ),
                  if (showSoldBy) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Terjual Oleh',
                      style: AppTypography.bodyMdSemiBold.copyWith(
                        color: AppColors.black0A0A,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MultiSelectDropdownField<CustomerServiceModel>(
                      displayText: _soldByDisplayText(),
                      expandedHint: 'Pilih Customer Service',
                      hasSelection: _draftFilter.selectedSoldBy.isNotEmpty,
                      isExpanded: _expandedSections
                          .contains(_ExpandedFilterSection.soldBy),
                      options: soldByOptions,
                      isSelected: (item) =>
                          _draftFilter.selectedSoldBy.contains(item),
                      optionLabel: (item) => item.name,
                      onHeaderTap: () =>
                          _toggleSection(_ExpandedFilterSection.soldBy),
                      onOptionTap: _toggleSoldByOption,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: TextButton(
                      onPressed: canReset ? _handleResetDraft : null,
                      child: Text(
                        'Reset Filter',
                        style: AppTypography.bodyMdMedium.copyWith(
                          color: canReset
                              ? AppColors.errorBase
                              : AppColors.errorBase.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  DsButton(
                    text: 'Terapkan',
                    height: 46,
                    borderRadius: AppRadius.md,
                    disabledBackgroundColor:
                        AppColors.primaryBase.withValues(alpha: 0.45),
                    state: canApply
                        ? DsButtonState.enabled
                        : DsButtonState.disabled,
                    onPressed: () => Navigator.of(context).pop(_draftFilter),
                  ),
                  SizedBox(height: bottomInset),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MultiSelectDropdownField<T> extends StatefulWidget {
  const _MultiSelectDropdownField({
    this.label,
    required this.displayText,
    required this.expandedHint,
    required this.hasSelection,
    required this.isExpanded,
    required this.options,
    required this.isSelected,
    required this.optionLabel,
    this.optionLeading,
    required this.onHeaderTap,
    required this.onOptionTap,
  });

  final String? label;
  final String displayText;
  final String expandedHint;
  final bool hasSelection;
  final bool isExpanded;
  final List<T> options;
  final bool Function(T item) isSelected;
  final String Function(T item) optionLabel;
  final Widget? Function(T item)? optionLeading;
  final VoidCallback onHeaderTap;
  final ValueChanged<T> onOptionTap;

  @override
  State<_MultiSelectDropdownField<T>> createState() =>
      _MultiSelectDropdownFieldState<T>();
}

class _MultiSelectDropdownFieldState<T>
    extends State<_MultiSelectDropdownField<T>> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppTypography.bodySmRegular.copyWith(
              color: AppColors.textDark,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        InkWell(
          onTap: widget.onHeaderTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md3,
              vertical: AppSpacing.md3,
            ),
            decoration: BoxDecoration(
              color: AppColors.alwaysWhite,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.borderColorEAEA),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.isExpanded
                        ? widget.expandedHint
                        : widget.displayText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMdRegular.copyWith(
                      color: (!widget.isExpanded && widget.hasSelection)
                          ? AppColors.black0A0A
                          : AppColors.grey600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  widget.isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: AppColors.grey700,
                ),
              ],
            ),
          ),
        ),
        if (widget.isExpanded) ...[
          const SizedBox(height: AppSpacing.xs),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 170),
            decoration: BoxDecoration(
              color: AppColors.alwaysWhite,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.borderColorEAEA),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: widget.options.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md3,
                        vertical: AppSpacing.md,
                      ),
                      child: Text(
                        'Tidak ada data',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmRegular.copyWith(
                          color: AppColors.grey600,
                        ),
                      ),
                    )
                  : Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      thickness: 4,
                      radius: const Radius.circular(4),
                      child: ListView.builder(
                        controller: _scrollController,
                        shrinkWrap: true,
                        padding:
                            const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                        itemCount: widget.options.length,
                        itemBuilder: (context, index) {
                          final option = widget.options[index];
                          final selected = widget.isSelected(option);
                          final leading = widget.optionLeading?.call(option);
                          return InkWell(
                            onTap: () => widget.onOptionTap(option),
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 2,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md3,
                                vertical: AppSpacing.sm + 2,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primaryLight
                                    : AppColors.alwaysWhite,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                              ),
                              child: Row(
                                children: [
                                  if (leading != null) ...[
                                    leading,
                                    const SizedBox(width: AppSpacing.sm),
                                  ],
                                  Expanded(
                                    child: Text(
                                      widget.optionLabel(option),
                                      style:
                                          AppTypography.bodyMdRegular.copyWith(
                                        color: AppColors.black0A0A,
                                      ),
                                    ),
                                  ),
                                  if (selected)
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: AppColors.black0A0A,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DatePickerBox extends StatelessWidget {
  const _DatePickerBox({
    required this.label,
    required this.valueText,
    required this.hasValue,
    required this.onTap,
  });

  final String label;
  final String valueText;
  final bool hasValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmRegular.copyWith(
            color: AppColors.textDark,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md3,
              vertical: AppSpacing.md3,
            ),
            decoration: BoxDecoration(
              color: AppColors.alwaysWhite,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.borderColorEAEA),
            ),
            child: Text(
              valueText,
              style: AppTypography.bodyMdRegular.copyWith(
                color: hasValue ? AppColors.black0A0A : AppColors.grey600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

