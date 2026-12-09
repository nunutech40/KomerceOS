import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/entities/partner_sla_model.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class GetPartnerSlaUseCase {
  final KendalaRepository _repository;

  const GetPartnerSlaUseCase(this._repository);

  Future<Either<Failure, PartnerSlaModel>> call(String awb) {
    return _repository.getPartnerSla(awb);
  }
}

