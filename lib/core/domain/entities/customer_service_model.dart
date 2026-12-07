import 'package:equatable/equatable.dart';

class CustomerServiceModel extends Equatable {
  final int id;
  final String name;

  const CustomerServiceModel({
    required this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
}

