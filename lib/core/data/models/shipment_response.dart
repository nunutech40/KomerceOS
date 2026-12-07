import 'package:equatable/equatable.dart';
import 'package:komtim_partner/core/domain/entities/shipment_model.dart';

class ShipmentResponse extends Equatable {
  final int id;
  final String shippingName;
  final String? imagePath;

  const ShipmentResponse({
    required this.id,
    required this.shippingName,
    this.imagePath,
  });

  factory ShipmentResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};
    final rawImage = map['image_path']?.toString().trim();
    return ShipmentResponse(
      id: _parseInt(map['id']),
      shippingName: (map['shipping_name'] ?? '').toString(),
      imagePath: (rawImage == null || rawImage.isEmpty) ? null : rawImage,
    );
  }

  ShipmentModel toEntity() {
    return ShipmentModel(
      id: id,
      shippingName: shippingName,
      imagePath: imagePath,
    );
  }

  @override
  List<Object?> get props => [id, shippingName, imagePath];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

