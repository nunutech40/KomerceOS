import 'package:equatable/equatable.dart';

class TicketTypeModel extends Equatable {
  final int id;
  final String name;

  const TicketTypeModel({
    required this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
}

