import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:komtim_partner/core/domain/entities/awb_history_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_detail_model.dart';
import 'package:komtim_partner/core/domain/usecases/check_awb_use_case.dart';
import 'package:komtim_partner/core/domain/usecases/get_ticket_detail_use_case.dart';

part 'kendala_detail_event.dart';
part 'kendala_detail_state.dart';

class KendalaDetailBloc extends Bloc<KendalaDetailEvent, KendalaDetailState> {
  final GetTicketDetailUseCase getTicketDetailUseCase;
  final CheckAwbUseCase checkAwbUseCase;

  KendalaDetailBloc({
    required this.getTicketDetailUseCase,
    required this.checkAwbUseCase,
  }) : super(const KendalaDetailState()) {
    on<FetchKendalaDetailEvent>(_onFetch);
  }

  Future<void> _onFetch(
    FetchKendalaDetailEvent event,
    Emitter<KendalaDetailState> emit,
  ) async {
    if (event.ticketId <= 0) {
      emit(state.copyWith(
        status: KendalaDetailStatus.error,
        errorMessage: 'ID tiket tidak valid',
      ));
      return;
    }

    emit(state.copyWith(
      status: KendalaDetailStatus.loading,
      clearError: true,
    ));

    final initialAwb = event.awb?.trim() ?? '';
    final detailFuture = getTicketDetailUseCase.call(event.ticketId);
    final initialAwbFuture =
        initialAwb.isNotEmpty ? checkAwbUseCase.call(initialAwb) : null;

    final detailResult = await detailFuture;
    final initialAwbResult =
        initialAwbFuture == null ? null : await initialAwbFuture;

    TicketDetailModel? detail;
    String? detailError;
    detailResult.fold(
      (failure) => detailError = failure.message,
      (data) => detail = data,
    );

    if (detail == null) {
      emit(state.copyWith(
        status: KendalaDetailStatus.error,
        errorMessage: detailError ?? 'Detail kendala tidak ditemukan',
      ));
      return;
    }

    AwbCheckModel? awbData;
    initialAwbResult?.fold((_) {}, (data) => awbData = data);

    final resolvedAwb = detail!.noResi.trim();
    if (resolvedAwb.isNotEmpty && resolvedAwb != initialAwb) {
      final fallbackResult = await checkAwbUseCase.call(resolvedAwb);
      fallbackResult.fold((_) {}, (data) => awbData = data);
    }

    emit(state.copyWith(
      status: KendalaDetailStatus.loaded,
      detail: detail,
      awbHistory: awbData,
      clearError: true,
    ));
  }
}

