part of 'kendala_summary_bloc.dart';

enum KendalaSummaryStatus {
  initial,
  loading,
  loaded,
  error,
}

class KendalaSummaryState extends Equatable {
  final KendalaSummaryStatus status;
  final TicketCountModel? data;
  final String? errorMessage;

  const KendalaSummaryState({
    this.status = KendalaSummaryStatus.initial,
    this.data,
    this.errorMessage,
  });

  KendalaSummaryState copyWith({
    KendalaSummaryStatus? status,
    TicketCountModel? data,
    String? errorMessage,
    bool clearError = false,
  }) {
    return KendalaSummaryState(
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, data, errorMessage];
}

