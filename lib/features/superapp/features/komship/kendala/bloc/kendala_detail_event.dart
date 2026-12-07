part of 'kendala_detail_bloc.dart';

@immutable
abstract class KendalaDetailEvent extends Equatable {
  const KendalaDetailEvent();

  @override
  List<Object?> get props => [];
}

class FetchKendalaDetailEvent extends KendalaDetailEvent {
  final int ticketId;
  final String? awb;

  const FetchKendalaDetailEvent({
    required this.ticketId,
    this.awb,
  });

  @override
  List<Object?> get props => [ticketId, awb];
}

