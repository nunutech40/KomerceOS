part of 'kendala_detail_bloc.dart';

enum KendalaDetailStatus {
  initial,
  loading,
  loaded,
  error,
}

class KendalaDetailState extends Equatable {
  final KendalaDetailStatus status;
  final TicketDetailModel? detail;
  final AwbCheckModel? awbHistory;
  final PartnerSlaModel? sla;
  final String? errorMessage;

  const KendalaDetailState({
    this.status = KendalaDetailStatus.initial,
    this.detail,
    this.awbHistory,
    this.sla,
    this.errorMessage,
  });

  KendalaDetailState copyWith({
    KendalaDetailStatus? status,
    TicketDetailModel? detail,
    AwbCheckModel? awbHistory,
    PartnerSlaModel? sla,
    String? errorMessage,
    bool clearError = false,
  }) {
    return KendalaDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      awbHistory: awbHistory ?? this.awbHistory,
      sla: sla ?? this.sla,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, detail, awbHistory, sla, errorMessage];
}

