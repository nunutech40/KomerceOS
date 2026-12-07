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
  final String? errorMessage;

  const KendalaDetailState({
    this.status = KendalaDetailStatus.initial,
    this.detail,
    this.awbHistory,
    this.errorMessage,
  });

  KendalaDetailState copyWith({
    KendalaDetailStatus? status,
    TicketDetailModel? detail,
    AwbCheckModel? awbHistory,
    String? errorMessage,
    bool clearError = false,
  }) {
    return KendalaDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      awbHistory: awbHistory ?? this.awbHistory,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, detail, awbHistory, errorMessage];
}

