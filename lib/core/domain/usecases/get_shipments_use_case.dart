import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/entities/shipment_model.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class GetShipmentsUseCase {
  final KendalaRepository repository;

  GetShipmentsUseCase(this.repository);

  Future<Either<Failure, List<ShipmentModel>>> call() {
    return repository.getShipments();
  }
}

