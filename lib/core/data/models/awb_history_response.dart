import 'package:equatable/equatable.dart';
import 'package:komtim_partner/core/domain/entities/awb_history_model.dart';

class AwbHistoryItemResponse extends Equatable {
  final String date;
  final String desc;
  final String code;
  final String status;
  final int sendWa;
  final String? type;
  final String? notes;
  final String? proofImage;
  final List<String> proofImages;

  const AwbHistoryItemResponse({
    this.date = '',
    this.desc = '',
    this.code = '',
    this.status = '',
    this.sendWa = 0,
    this.type,
    this.notes,
    this.proofImage,
    this.proofImages = const [],
  });

  factory AwbHistoryItemResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};

    final proofImages = <String>[];
    final rawProofs = map['proof_images'];
    if (rawProofs is List) {
      for (final item in rawProofs) {
        final text = item?.toString().trim() ?? '';
        if (text.isNotEmpty) proofImages.add(text);
      }
    }

    return AwbHistoryItemResponse(
      date: (map['date'] ?? '').toString().trim(),
      desc: (map['desc'] ?? '').toString().trim(),
      code: (map['code'] ?? '').toString().trim(),
      status: (map['status'] ?? '').toString().trim(),
      sendWa: _parseInt(map['send_wa']),
      type: _parseNullableString(map['type']),
      notes: _parseNullableString(map['notes']),
      proofImage: _parseNullableString(map['proof_image']),
      proofImages: proofImages,
    );
  }

  AwbHistoryItemModel toEntity() {
    return AwbHistoryItemModel(
      date: date,
      desc: desc,
      code: code,
      status: status,
      sendWa: sendWa,
      type: type,
      notes: notes,
      proofImage: proofImage,
      proofImages: proofImages,
    );
  }

  @override
  List<Object?> get props => [
        date,
        desc,
        code,
        status,
        sendWa,
        type,
        notes,
        proofImage,
        proofImages,
      ];
}

class AwbCheckResponse extends Equatable {
  final String airwayBill;
  final String? shippingIcon;
  final int countStuckDay;
  final List<AwbHistoryItemResponse> history;

  const AwbCheckResponse({
    this.airwayBill = '',
    this.shippingIcon,
    this.countStuckDay = 0,
    this.history = const [],
  });

  factory AwbCheckResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};

    final history = <AwbHistoryItemResponse>[];
    final rawHistory = map['history'];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is Map) {
          history.add(AwbHistoryItemResponse.fromJson(item));
        }
      }
    }

    return AwbCheckResponse(
      airwayBill: (map['airway_bill'] ?? '').toString().trim(),
      shippingIcon: _parseNullableString(map['shipping_icon']),
      countStuckDay: _parseInt(map['count_stuck_day']),
      history: history,
    );
  }

  AwbCheckModel toEntity() {
    return AwbCheckModel(
      airwayBill: airwayBill,
      shippingIcon: shippingIcon,
      countStuckDay: countStuckDay,
      history: history.map((e) => e.toEntity()).toList(),
    );
  }

  @override
  List<Object?> get props => [airwayBill, shippingIcon, countStuckDay, history];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

String? _parseNullableString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

