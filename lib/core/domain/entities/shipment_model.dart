import 'package:equatable/equatable.dart';

class ShipmentModel extends Equatable {
  final int id;
  final String shippingName;
  final String? imagePath;

  const ShipmentModel({
    required this.id,
    required this.shippingName,
    this.imagePath,
  });

  @override
  List<Object?> get props => [id, shippingName, imagePath];
}

