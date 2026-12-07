import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:komtim_partner/core/domain/entities/ticket_list_model.dart';
import 'package:komtim_partner/core/domain/usecases/get_ticket_list_use_case.dart';

part 'kendala_list_event.dart';
part 'kendala_list_state.dart';

class KendalaListBloc extends Bloc<KendalaListEvent, KendalaListState> {
  final GetTicketListUseCase getTicketListUseCase;

  KendalaListBloc({required this.getTicketListUseCase})
      : super(const KendalaListState()) {
    on<FetchKendalaListEvent>(_onFetch, transformer: restartable());
    on<LoadMoreKendalaListEvent>(_onLoadMore, transformer: droppable());
  }

  Future<void> _onFetch(
    FetchKendalaListEvent event,
    Emitter<KendalaListState> emit,
  ) async {
    final firstPageParams = event.params.copyWith(page: 1);
    emit(state.copyWith(
      status: KendalaListStatus.loading,
      activeParams: firstPageParams,
      isLoadingMore: false,
      clearError: true,
    ));

    final result = await getTicketListUseCase.call(firstPageParams);
    result.fold(
      (failure) => emit(state.copyWith(
        status: KendalaListStatus.error,
        errorMessage: failure.message,
      )),
      (data) => emit(state.copyWith(
        status: KendalaListStatus.loaded,
        items: data.items,
        currentPage: data.currentPage,
        lastPage: data.lastPage,
        total: data.total,
        isLoadingMore: false,
        clearError: true,
      )),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreKendalaListEvent event,
    Emitter<KendalaListState> emit,
  ) async {
    if (state.status != KendalaListStatus.loaded ||
        state.isLoadingMore ||
        state.hasReachedMax) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, clearError: true));
    final nextPageParams = state.activeParams.copyWith(
      page: state.currentPage + 1,
    );

    final result = await getTicketListUseCase.call(nextPageParams);
    result.fold(
      (failure) => emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: failure.message,
      )),
      (data) => emit(state.copyWith(
        items: [...state.items, ...data.items],
        currentPage: data.currentPage,
        lastPage: data.lastPage,
        total: data.total,
        isLoadingMore: false,
        activeParams: nextPageParams,
        clearError: true,
      )),
    );
  }
}

