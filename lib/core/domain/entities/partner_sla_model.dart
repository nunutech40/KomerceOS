import 'package:equatable/equatable.dart';

class PartnerSlaModel extends Equatable {
  final int deliveryAttempt;
  final int holdPackageDays;

  const PartnerSlaModel({
    this.deliveryAttempt = 0,
    this.holdPackageDays = 0,
  });

  @override
  List<Object?> get props => [deliveryAttempt, holdPackageDays];
}

