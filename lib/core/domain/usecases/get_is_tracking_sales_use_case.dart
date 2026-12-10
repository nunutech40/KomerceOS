import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class GetIsTrackingSalesUseCase {
  final KendalaRepository _repository;

  const GetIsTrackingSalesUseCase(this._repository);

  Future<Either<Failure, bool>> call() {
    return _repository.getIsTrackingSales();
  }
}

