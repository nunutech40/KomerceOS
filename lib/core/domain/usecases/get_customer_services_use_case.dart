import 'package:dartz/dartz.dart';
import 'package:komtim_partner/common/failure.dart';
import 'package:komtim_partner/core/domain/entities/customer_service_model.dart';
import 'package:komtim_partner/core/domain/repositories/kendala_repository.dart';

class GetCustomerServicesUseCase {
  final KendalaRepository repository;

  GetCustomerServicesUseCase(this.repository);

  Future<Either<Failure, List<CustomerServiceModel>>> call() {
    return repository.getCustomerServices();
  }
}

