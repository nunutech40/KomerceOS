part of 'kendala_filter_bloc.dart';

@immutable
abstract class KendalaFilterEvent extends Equatable {
  const KendalaFilterEvent();

  @override
  List<Object?> get props => [];
}

class FetchKendalaFilterOptionsEvent extends KendalaFilterEvent {
  final bool includeCustomerServices;

  const FetchKendalaFilterOptionsEvent({
    this.includeCustomerServices = false,
  });

  @override
  List<Object?> get props => [includeCustomerServices];
}

