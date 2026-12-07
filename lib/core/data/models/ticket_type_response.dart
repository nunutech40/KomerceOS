import 'package:equatable/equatable.dart';
import 'package:komtim_partner/core/domain/entities/ticket_type_model.dart';

class TicketTypeResponse extends Equatable {
  final int id;
  final String name;

  const TicketTypeResponse({
    required this.id,
    required this.name,
  });

  factory TicketTypeResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};
    return TicketTypeResponse(
      id: _parseInt(map['id']),
      name: (map['name'] ?? '').toString(),
    );
  }

  TicketTypeModel toEntity() {
    return TicketTypeModel(id: id, name: name);
  }

  @override
  List<Object?> get props => [id, name];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

