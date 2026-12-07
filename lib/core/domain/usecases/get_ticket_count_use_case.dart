import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/entities/ticket_count_model.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class GetTicketCountUseCase {
  final KendalaRepository repository;

  GetTicketCountUseCase(this.repository);

  Future<Either<Failure, TicketCountModel>> call() {
    return repository.getTicketCount();
  }
}

