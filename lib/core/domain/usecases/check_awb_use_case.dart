import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/entities/awb_history_model.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class CheckAwbUseCase {
  final KendalaRepository repository;

  CheckAwbUseCase(this.repository);

  Future<Either<Failure, AwbCheckModel>> call(String awb) {
    return repository.checkAwb(awb);
  }
}

