part of 'kendala_summary_bloc.dart';

@immutable
abstract class KendalaSummaryEvent extends Equatable {
  const KendalaSummaryEvent();

  @override
  List<Object?> get props => [];
}

class FetchKendalaSummaryEvent extends KendalaSummaryEvent {
  const FetchKendalaSummaryEvent();
}

