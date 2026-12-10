import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:komtim_partner/core/domain/entities/customer_service_model.dart';
import 'package:komtim_partner/core/domain/entities/shipment_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_type_model.dart';
import 'package:komtim_partner/core/domain/usecases/get_customer_services_use_case.dart';
import 'package:komtim_partner/core/domain/usecases/get_is_tracking_sales_use_case.dart';
import 'package:komtim_partner/core/domain/usecases/get_shipments_use_case.dart';
import 'package:komtim_partner/core/domain/usecases/get_ticket_types_use_case.dart';

part 'kendala_filter_event.dart';
part 'kendala_filter_state.dart';

class KendalaFilterBloc extends Bloc<KendalaFilterEvent, KendalaFilterState> {
  final GetTicketTypesUseCase getTicketTypesUseCase;
  final GetShipmentsUseCase getShipmentsUseCase;
  final GetCustomerServicesUseCase getCustomerServicesUseCase;
  final GetIsTrackingSalesUseCase getIsTrackingSalesUseCase;

  KendalaFilterBloc({
    required this.getTicketTypesUseCase,
    required this.getShipmentsUseCase,
    required this.getCustomerServicesUseCase,
    required this.getIsTrackingSalesUseCase,
  }) : super(const KendalaFilterState()) {
    on<FetchKendalaFilterOptionsEvent>(_onFetchOptions);
  }

  Future<void> _onFetchOptions(
    FetchKendalaFilterOptionsEvent event,
    Emitter<KendalaFilterState> emit,
  ) async {
    if (state.status == KendalaFilterStatus.loading) return;

    emit(state.copyWith(
      status: KendalaFilterStatus.loading,
      clearError: true,
    ));

    final typesFuture = getTicketTypesUseCase.call();
    final shipmentsFuture = getShipmentsUseCase.call();
    final trackingSalesFuture = getIsTrackingSalesUseCase.call();

    final typesResult = await typesFuture;
    final shipmentsResult = await shipmentsFuture;
    final trackingSalesResult = await trackingSalesFuture;

    bool nextIsTrackingSales = state.isTrackingSales;
    trackingSalesResult.fold(
      (_) => nextIsTrackingSales = false,
      (value) => nextIsTrackingSales = value,
    );

    final shouldFetchCs =
        event.includeCustomerServices || nextIsTrackingSales;
    final csResult =
        shouldFetchCs ? await getCustomerServicesUseCase.call() : null;

    String? errorMessage;
    List<TicketTypeModel> nextTypes = state.ticketTypes;
    List<ShipmentModel> nextShipments = state.shipments;
    List<CustomerServiceModel> nextCustomerServices = state.customerServices;

    typesResult.fold(
      (failure) => errorMessage ??= failure.message,
      (types) => nextTypes = types,
    );
    shipmentsResult.fold(
      (failure) => errorMessage ??= failure.message,
      (shipments) => nextShipments = shipments,
    );
    csResult?.fold(
      (failure) => errorMessage ??= failure.message,
      (items) => nextCustomerServices = items,
    );

    if (errorMessage != null &&
        nextTypes.isEmpty &&
        nextShipments.isEmpty &&
        nextCustomerServices.isEmpty) {
      emit(state.copyWith(
        status: KendalaFilterStatus.error,
        isTrackingSales: nextIsTrackingSales,
        errorMessage: errorMessage,
      ));
      return;
    }

    emit(state.copyWith(
      status: KendalaFilterStatus.loaded,
      ticketTypes: nextTypes,
      shipments: nextShipments,
      customerServices: nextCustomerServices,
      isTrackingSales: nextIsTrackingSales,
      clearError: true,
    ));
  }
}

