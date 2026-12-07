import 'package:equatable/equatable.dart';
import 'package:komtim_partner/core/domain/entities/customer_service_model.dart';

class CustomerServiceResponse extends Equatable {
  final int id;
  final String name;
  final String? deletedAt;

  const CustomerServiceResponse({
    required this.id,
    required this.name,
    this.deletedAt,
  });

  factory CustomerServiceResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};
    final rawDeletedAt = map['deleted_at']?.toString().trim();
    return CustomerServiceResponse(
      id: _parseInt(map['id']),
      name: (map['name'] ?? '').toString(),
      deletedAt:
          (rawDeletedAt == null || rawDeletedAt.isEmpty || rawDeletedAt == 'null')
              ? null
              : rawDeletedAt,
    );
  }

  CustomerServiceModel toEntity() {
    return CustomerServiceModel(id: id, name: name);
  }

  @override
  List<Object?> get props => [id, name, deletedAt];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

