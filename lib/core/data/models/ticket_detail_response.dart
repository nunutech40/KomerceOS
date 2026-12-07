import 'package:equatable/equatable.dart';
import 'package:komtim_partner/core/domain/entities/ticket_detail_model.dart';

class ClaimReturResponse extends Equatable {
  final int? statusClaim;
  final String? notes;

  const ClaimReturResponse({
    this.statusClaim,
    this.notes,
  });

  factory ClaimReturResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};

    return ClaimReturResponse(
      statusClaim: _parseNullableInt(map['status_claim']),
      notes: _parseNullableString(map['notes']),
    );
  }

  ClaimReturModel toEntity() {
    return ClaimReturModel(
      statusClaim: statusClaim,
      notes: notes,
    );
  }

  @override
  List<Object?> get props => [statusClaim, notes];
}

class TicketDetailResponse extends Equatable {
  final int id;
  final int? orderId;
  final String ticketNo;
  final String noResi;
  final String partnerName;
  final int grandTotal;
  final String customerName;
  final String? customerPhone;
  final String shipping;
  final String ticketType;
  final String description;
  final List<String> files;
  final String orderStatus;
  final int? ticketStatus;
  final int nilaiCod;
  final String? paymentMethod;
  final String dateUpdated;
  final ClaimReturResponse? claimRetur;

  const TicketDetailResponse({
    required this.id,
    this.orderId,
    this.ticketNo = '',
    this.noResi = '',
    this.partnerName = '',
    this.grandTotal = 0,
    this.customerName = '',
    this.customerPhone,
    this.shipping = '',
    this.ticketType = '',
    this.description = '-',
    this.files = const [],
    this.orderStatus = '',
    this.ticketStatus,
    this.nilaiCod = 0,
    this.paymentMethod,
    this.dateUpdated = '',
    this.claimRetur,
  });

  factory TicketDetailResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};

    final files = <String>[];
    final rawFiles = map['file'];
    if (rawFiles is List) {
      for (final item in rawFiles) {
        if (item is String && item.trim().isNotEmpty) {
          files.add(item.trim());
        } else if (item is Map) {
          final path = (item['path'] ?? item['url'] ?? '').toString().trim();
          if (path.isNotEmpty) files.add(path);
        }
      }
    }

    return TicketDetailResponse(
      id: _parseInt(map['id']),
      orderId: _parseNullableInt(map['order_id']),
      ticketNo: _parseString(map['ticket_no']),
      noResi: _parseString(map['no_resi']),
      partnerName: _parseString(map['partner_name']),
      grandTotal: _parseInt(map['grand_total']),
      customerName: _parseString(map['customer_name']).trim(),
      customerPhone: _parseNullableString(map['customer_phone']),
      shipping: _parseString(map['shipping']),
      ticketType: _parseString(map['ticket_type']),
      description: _parseString(map['description'], fallback: '-'),
      files: files,
      orderStatus: _parseString(map['order_status']),
      ticketStatus: _parseNullableInt(map['ticket_status']),
      nilaiCod: _parseInt(map['nilai_cod']),
      paymentMethod: _parseNullableString(map['payment_method']),
      dateUpdated: _parseString(map['date_updated']),
      claimRetur: map['claim_retur'] is Map
          ? ClaimReturResponse.fromJson(map['claim_retur'])
          : null,
    );
  }

  TicketDetailModel toEntity() {
    return TicketDetailModel(
      id: id,
      orderId: orderId,
      ticketNo: ticketNo,
      noResi: noResi,
      partnerName: partnerName,
      grandTotal: grandTotal,
      customerName: customerName,
      customerPhone: customerPhone,
      shipping: shipping,
      ticketType: ticketType,
      description: description,
      files: files,
      orderStatus: orderStatus,
      ticketStatus: ticketStatus,
      nilaiCod: nilaiCod,
      paymentMethod: paymentMethod,
      dateUpdated: dateUpdated,
      claimRetur: claimRetur?.toEntity(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        orderId,
        ticketNo,
        noResi,
        partnerName,
        grandTotal,
        customerName,
        customerPhone,
        shipping,
        ticketType,
        description,
        files,
        orderStatus,
        ticketStatus,
        nilaiCod,
        paymentMethod,
        dateUpdated,
        claimRetur,
      ];
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

int? _parseNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

String _parseString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final text = value.toString();
  return text.isEmpty ? fallback : text;
}

String? _parseNullableString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

