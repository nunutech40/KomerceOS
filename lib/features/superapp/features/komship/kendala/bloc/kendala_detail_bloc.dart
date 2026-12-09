import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:komtim_partner/core/domain/entities/awb_history_model.dart';
import 'package:komtim_partner/core/domain/entities/partner_sla_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_detail_model.dart';
import 'package:komtim_partner/core/domain/usecases/check_awb_use_case.dart';
import 'package:komtim_partner/core/domain/usecases/get_partner_sla_use_case.dart';
import 'package:komtim_partner/core/domain/usecases/get_ticket_detail_use_case.dart';

part 'kendala_detail_event.dart';
part 'kendala_detail_state.dart';

class KendalaDetailBloc extends Bloc<KendalaDetailEvent, KendalaDetailState> {
  final GetTicketDetailUseCase getTicketDetailUseCase;
  final CheckAwbUseCase checkAwbUseCase;
  final GetPartnerSlaUseCase getPartnerSlaUseCase;

  KendalaDetailBloc({
    required this.getTicketDetailUseCase,
    required this.checkAwbUseCase,
    required this.getPartnerSlaUseCase,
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

    final detailResult = await getTicketDetailUseCase.call(event.ticketId);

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
    PartnerSlaModel? slaData;
    final resolvedAwb = detail!.noResi.trim();
    if (resolvedAwb.isNotEmpty) {
      final awbFuture = checkAwbUseCase.call(resolvedAwb);
      final slaFuture = getPartnerSlaUseCase.call(resolvedAwb);
      final awbResult = await awbFuture;
      final slaResult = await slaFuture;
      awbResult.fold((_) {}, (data) => awbData = data);
      slaResult.fold((_) {}, (data) => slaData = data);
    }

    emit(state.copyWith(
      status: KendalaDetailStatus.loaded,
      detail: detail,
      awbHistory: awbData,
      sla: slaData,
      clearError: true,
    ));
  }
}

