import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/entities/ticket_detail_model.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class GetTicketDetailUseCase {
  final KendalaRepository repository;

  GetTicketDetailUseCase(this.repository);

  Future<Either<Failure, TicketDetailModel>> call(int ticketId) {
    return repository.getTicketDetail(ticketId);
  }
}

