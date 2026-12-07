import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/entities/ticket_type_model.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class GetTicketTypesUseCase {
  final KendalaRepository repository;

  GetTicketTypesUseCase(this.repository);

  Future<Either<Failure, List<TicketTypeModel>>> call() {
    return repository.getTicketTypes();
  }
}

