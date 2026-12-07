import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:komtim_partner/core/domain/entities/ticket_count_model.dart';
import 'package:komtim_partner/core/domain/usecases/get_ticket_count_use_case.dart';

part 'kendala_summary_event.dart';
part 'kendala_summary_state.dart';

class KendalaSummaryBloc
    extends Bloc<KendalaSummaryEvent, KendalaSummaryState> {
  final GetTicketCountUseCase getTicketCountUseCase;

  KendalaSummaryBloc({required this.getTicketCountUseCase})
      : super(const KendalaSummaryState()) {
    on<FetchKendalaSummaryEvent>(_onFetch);
  }

  Future<void> _onFetch(
    FetchKendalaSummaryEvent event,
    Emitter<KendalaSummaryState> emit,
  ) async {
    emit(state.copyWith(
      status: KendalaSummaryStatus.loading,
      clearError: true,
    ));

    final result = await getTicketCountUseCase.call();
    result.fold(
      (failure) => emit(state.copyWith(
        status: KendalaSummaryStatus.error,
        errorMessage: failure.message,
      )),
      (data) => emit(state.copyWith(
        status: KendalaSummaryStatus.loaded,
        data: data,
        clearError: true,
      )),
    );
  }
}

