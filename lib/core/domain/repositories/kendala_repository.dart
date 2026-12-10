import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/entities/awb_history_model.dart';
import 'package:komtim_partner/core/domain/entities/customer_service_model.dart';
import 'package:komtim_partner/core/domain/entities/partner_sla_model.dart';
import 'package:komtim_partner/core/domain/entities/shipment_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_count_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_detail_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_list_model.dart';
import 'package:komtim_partner/core/domain/entities/ticket_type_model.dart';

abstract class KendalaRepository {
  Future<Either<Failure, TicketCountModel>> getTicketCount();
  Future<Either<Failure, TicketListModel>> getTicketList(
      TicketListParams params);
  Future<Either<Failure, List<TicketTypeModel>>> getTicketTypes();
  Future<Either<Failure, List<ShipmentModel>>> getShipments();
  Future<Either<Failure, List<CustomerServiceModel>>> getCustomerServices();
  Future<Either<Failure, TicketDetailModel>> getTicketDetail(int ticketId);
  Future<Either<Failure, AwbCheckModel>> checkAwb(String awb);
  Future<Either<Failure, PartnerSlaModel>> getPartnerSla(String awb);
  Future<Either<Failure, bool>> getIsTrackingSales();
}

