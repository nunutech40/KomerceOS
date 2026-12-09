import 'package:equatable/equatable.dart';
import 'package:komtim_partner/core/domain/entities/ticket_list_model.dart';

class TicketListResponse extends Equatable {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  final List<TicketItemResponse> items;

  const TicketListResponse({
    this.currentPage = 1,
    this.perPage = 10,
    this.total = 0,
    this.lastPage = 1,
    this.items = const [],
  });

  factory TicketListResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};
    final rawItems = map['data'];
    final items = <TicketItemResponse>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          items.add(TicketItemResponse.fromJson(item));
        }
      }
    }

    return TicketListResponse(
      currentPage: _parseInt(map['current_page'], fallback: 1),
      perPage: _parseInt(map['per_page'], fallback: 10),
      total: _parseInt(map['total']),
      lastPage: _parseInt(map['last_page'], fallback: 1),
      items: items,
    );
  }

  TicketListModel toEntity() {
    return TicketListModel(
      currentPage: currentPage,
      perPage: perPage,
      total: total,
      lastPage: lastPage,
      items: items.map((e) => e.toEntity()).toList(),
    );
  }

  @override
  List<Object?> get props => [currentPage, perPage, total, lastPage, items];
}

class TicketItemResponse extends Equatable {
  final int? id;
  final String ticketNo;
  final String noResi;
  final int? ticketStatus;
  final String orderStatus;
  final String shipping;
  final String? shippingImagePath;
  final int? statusPriority;
  final int? isClaimRetur;
  final String name;
  final String customerName;
  final String? adminCs;
  final int? trackingSalesId;
  final String? trackingSalesName;
  final String dateCreated;
  final String? dateUpdated;
  final int totalUnreadChat;

  const TicketItemResponse({
    this.id,
    this.ticketNo = '',
    this.noResi = '',
    this.ticketStatus,
    this.orderStatus = '',
    this.shipping = '',
    this.shippingImagePath,
    this.statusPriority,
    this.isClaimRetur,
    this.name = '',
    this.customerName = '',
    this.adminCs,
    this.trackingSalesId,
    this.trackingSalesName,
    this.dateCreated = '',
    this.dateUpdated,
    this.totalUnreadChat = 0,
  });

  factory TicketItemResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};
    final historyCount = map['history_ticket_count_mitra'];
    final historyMap = historyCount is Map
        ? Map<String, dynamic>.from(historyCount)
        : <String, dynamic>{};

    return TicketItemResponse(
      id: _parseNullableInt(map['id']),
      ticketNo: _parseString(map['ticket_no']),
      noResi: _parseString(map['no_resi']),
      ticketStatus: _parseNullableInt(map['ticket_status']),
      orderStatus: _parseString(map['order_status']),
      shipping: _parseString(map['shipping']),
      shippingImagePath: _parseNullableString(map['shipping_image_path']),
      statusPriority: _parseNullableInt(map['status_priority']),
      isClaimRetur: _parseNullableInt(map['is_claim_retur']),
      name: _parseString(map['name']),
      customerName: _parseString(map['customer_name']),
      adminCs: _parseNullableString(map['admin_cs']),
      trackingSalesId: _parseNullableInt(map['tracking_sales_id']),
      trackingSalesName: _parseNullableString(map['tracking_sales_name']),
      dateCreated: _parseString(map['date_created']),
      dateUpdated: _parseNullableString(map['date_updated']),
      totalUnreadChat: _parseInt(historyMap['total_unread_chat']),
    );
  }

  TicketItemModel toEntity() {
    return TicketItemModel(
      id: id,
      ticketNo: ticketNo,
      noResi: noResi,
      ticketStatus: ticketStatus,
      orderStatus: orderStatus,
      shipping: shipping,
      shippingImagePath: shippingImagePath,
      statusPriority: statusPriority,
      isClaimRetur: isClaimRetur,
      name: name,
      customerName: customerName,
      adminCs: adminCs,
      trackingSalesId: trackingSalesId,
      trackingSalesName: trackingSalesName,
      dateCreated: dateCreated,
      dateUpdated: dateUpdated,
      totalUnreadChat: totalUnreadChat,
    );
  }

  @override
  List<Object?> get props => [
        id,
        ticketNo,
        noResi,
        ticketStatus,
        orderStatus,
        shipping,
        shippingImagePath,
        statusPriority,
        isClaimRetur,
        name,
        customerName,
        adminCs,
        trackingSalesId,
        trackingSalesName,
        dateCreated,
        dateUpdated,
        totalUnreadChat,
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

String _parseString(dynamic value) {
  if (value == null) return '';
  return value.toString();
}

String? _parseNullableString(dynamic value) {
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}

