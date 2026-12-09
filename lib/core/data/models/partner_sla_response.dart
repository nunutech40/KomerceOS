import 'package:equatable/equatable.dart';
import 'package:komtim_partner/core/domain/entities/partner_sla_model.dart';

class PartnerSlaResponse extends Equatable {
  final int deliveryAttempt;
  final int holdPackageDays;

  const PartnerSlaResponse({
    this.deliveryAttempt = 0,
    this.holdPackageDays = 0,
  });

  factory PartnerSlaResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};

    return PartnerSlaResponse(
      deliveryAttempt: _parseInt(map['delivery_attempt']),
      holdPackageDays: _parseInt(map['hold_package_days']),
    );
  }

  PartnerSlaModel toEntity() {
    return PartnerSlaModel(
      deliveryAttempt: deliveryAttempt,
      holdPackageDays: holdPackageDays,
    );
  }

  @override
  List<Object?> get props => [deliveryAttempt, holdPackageDays];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

