part of 'kendala_filter_bloc.dart';

enum KendalaFilterStatus {
  initial,
  loading,
  loaded,
  error,
}

class KendalaFilterState extends Equatable {
  final KendalaFilterStatus status;
  final List<TicketTypeModel> ticketTypes;
  final List<ShipmentModel> shipments;
  final List<CustomerServiceModel> customerServices;
  final String? errorMessage;

  const KendalaFilterState({
    this.status = KendalaFilterStatus.initial,
    this.ticketTypes = const [],
    this.shipments = const [],
    this.customerServices = const [],
    this.errorMessage,
  });

  KendalaFilterState copyWith({
    KendalaFilterStatus? status,
    List<TicketTypeModel>? ticketTypes,
    List<ShipmentModel>? shipments,
    List<CustomerServiceModel>? customerServices,
    String? errorMessage,
    bool clearError = false,
  }) {
    return KendalaFilterState(
      status: status ?? this.status,
      ticketTypes: ticketTypes ?? this.ticketTypes,
      shipments: shipments ?? this.shipments,
      customerServices: customerServices ?? this.customerServices,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props =>
      [status, ticketTypes, shipments, customerServices, errorMessage];
}

