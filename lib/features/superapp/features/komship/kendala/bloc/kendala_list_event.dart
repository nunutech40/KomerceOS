part of 'kendala_list_bloc.dart';

@immutable
abstract class KendalaListEvent extends Equatable {
  const KendalaListEvent();

  @override
  List<Object?> get props => [];
}

class FetchKendalaListEvent extends KendalaListEvent {
  final TicketListParams params;

  const FetchKendalaListEvent({this.params = const TicketListParams()});

  @override
  List<Object?> get props => [params];
}

class LoadMoreKendalaListEvent extends KendalaListEvent {
  const LoadMoreKendalaListEvent();
}

