import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/data/datasources/remote/kendala_remote_datasource.dart';
import 'package:komtim_partner/core/data/repositories/base_repository.dart';
import 'package:komtim_partner/core/domain/entities/awb_history_model.dart';
import 'package:komtim_partner/core/domain/entities/customer_service_model.dart';
import 'package:komtim_partner/core/domain/entities/partner_sla_model.dart';
import 'package:komtim_partner/core/domain/entities/shipment_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_count_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_detail_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_list_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_type_model.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class KendalaRepositoryImpl extends BaseRepository
    implements KendalaRepository {
  final KendalaRemoteDataSource remoteDataSource;

  KendalaRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, TicketCountModel>> getTicketCount() {
    return executeEither<TicketCountModel>(() async {
      final response = await remoteDataSource.getTicketCount();
      return response.toEntity();
    });
  }

  @override
  Future<Either<Failure, TicketListModel>> getTicketList(
      TicketListParams params) {
    return executeEither<TicketListModel>(() async {
      final response = await remoteDataSource.getTicketList(params);
      return response.toEntity();
    });
  }

  @override
  Future<Either<Failure, List<TicketTypeModel>>> getTicketTypes() {
    return executeEither<List<TicketTypeModel>>(() async {
      final response = await remoteDataSource.getTicketTypes();
      return response.map((e) => e.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<ShipmentModel>>> getShipments() {
    return executeEither<List<ShipmentModel>>(() async {
      final response = await remoteDataSource.getShipments();
      return response.map((e) => e.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<CustomerServiceModel>>> getCustomerServices() {
    return executeEither<List<CustomerServiceModel>>(() async {
      final response = await remoteDataSource.getCustomerServices();
      return response.map((e) => e.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, TicketDetailModel>> getTicketDetail(int ticketId) {
    return executeEither<TicketDetailModel>(() async {
      final response = await remoteDataSource.getTicketDetail(ticketId);
      return response.toEntity();
    });
  }

  @override
  Future<Either<Failure, AwbCheckModel>> checkAwb(String awb) {
    return executeEither<AwbCheckModel>(() async {
      final response = await remoteDataSource.checkAwb(awb);
      return response.toEntity();
    });
  }

  @override
  Future<Either<Failure, PartnerSlaModel>> getPartnerSla(String awb) {
    return executeEither<PartnerSlaModel>(() async {
      final response = await remoteDataSource.getPartnerSla(awb);
      return response.toEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> getIsTrackingSales() {
    return executeEither<bool>(() => remoteDataSource.getIsTrackingSales());
  }
}

