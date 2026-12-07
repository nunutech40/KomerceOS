part of 'kendala_list_bloc.dart';

enum KendalaListStatus {
  initial,
  loading,
  loaded,
  error,
}

class KendalaListState extends Equatable {
  final KendalaListStatus status;
  final List<TicketItemModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isLoadingMore;
  final TicketListParams activeParams;
  final String? errorMessage;

  const KendalaListState({
    this.status = KendalaListStatus.initial,
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.isLoadingMore = false,
    this.activeParams = const TicketListParams(),
    this.errorMessage,
  });

  bool get hasReachedMax => currentPage >= lastPage;

  KendalaListState copyWith({
    KendalaListStatus? status,
    List<TicketItemModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? isLoadingMore,
    TicketListParams? activeParams,
    String? errorMessage,
    bool clearError = false,
  }) {
    return KendalaListState(
      status: status ?? this.status,
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      activeParams: activeParams ?? this.activeParams,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        currentPage,
        lastPage,
        total,
        isLoadingMore,
        activeParams,
        errorMessage,
      ];
}

