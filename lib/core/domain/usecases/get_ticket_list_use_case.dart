import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/entities/ticket_list_model.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class GetTicketListUseCase {
  final KendalaRepository repository;

  GetTicketListUseCase(this.repository);

  Future<Either<Failure, TicketListModel>> call(TicketListParams params) {
    return repository.getTicketList(params);
  }
}

