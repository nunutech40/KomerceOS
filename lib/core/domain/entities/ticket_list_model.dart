import 'package:equatable/equatable.dart';

class TicketListParams extends Equatable {
  final List<int>? ticketStatuses;
  final int page;
  final int totalPerPage;
  final String? startDate;
  final String? endDate;
  final String? shipping;
  final List<int>? ticketTypeIds;
  final String? orderStatus;
  final int? isClaimRetur;
  final String? searchType;
  final String? search;
  final bool? unread;
  final String? soldBy;

  const TicketListParams({
    this.ticketStatuses,
    this.page = 1,
    this.totalPerPage = 10,
    this.startDate,
    this.endDate,
    this.shipping,
    this.ticketTypeIds,
    this.orderStatus,
    this.isClaimRetur,
    this.searchType,
    this.search,
    this.unread,
    this.soldBy,
  });

  TicketListParams copyWith({
    List<int>? ticketStatuses,
    bool clearTicketStatuses = false,
    int? page,
    int? totalPerPage,
    String? startDate,
    String? endDate,
    String? shipping,
    List<int>? ticketTypeIds,
    String? orderStatus,
    int? isClaimRetur,
    String? searchType,
    String? search,
    bool? unread,
    String? soldBy,
  }) {
    return TicketListParams(
      ticketStatuses:
          clearTicketStatuses ? null : (ticketStatuses ?? this.ticketStatuses),
      page: page ?? this.page,
      totalPerPage: totalPerPage ?? this.totalPerPage,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      shipping: shipping ?? this.shipping,
      ticketTypeIds: ticketTypeIds ?? this.ticketTypeIds,
      orderStatus: orderStatus ?? this.orderStatus,
      isClaimRetur: isClaimRetur ?? this.isClaimRetur,
      searchType: searchType ?? this.searchType,
      search: search ?? this.search,
      unread: unread ?? this.unread,
      soldBy: soldBy ?? this.soldBy,
    );
  }

  Map<String, dynamic> toQueryParameters() => {
        if (ticketStatuses != null && ticketStatuses!.isNotEmpty)
          'ticket_status': ticketStatuses!.join(','),
        'page': page,
        'total_per_page': totalPerPage,
        if (startDate != null && startDate!.isNotEmpty) 'start_date': startDate,
        if (endDate != null && endDate!.isNotEmpty) 'end_date': endDate,
        if (shipping != null && shipping!.isNotEmpty) 'shipping': shipping,
        if (ticketTypeIds != null && ticketTypeIds!.isNotEmpty)
          'ticket_type': ticketTypeIds!.join(','),
        if (orderStatus != null && orderStatus!.isNotEmpty)
          'order_status': orderStatus,
        if (isClaimRetur != null) 'is_claim_retur': isClaimRetur,
        if (searchType != null && searchType!.isNotEmpty)
          'search_type': searchType,
        if (search != null && search!.isNotEmpty) 'search': search,
        if (unread != null) 'unread': unread,
        if (soldBy != null && soldBy!.isNotEmpty) 'sold_by': soldBy,
      };

  @override
  List<Object?> get props => [
        ticketStatuses,
        page,
        totalPerPage,
        startDate,
        endDate,
        shipping,
        ticketTypeIds,
        orderStatus,
        isClaimRetur,
        searchType,
        search,
        unread,
        soldBy,
      ];
}

class TicketItemModel extends Equatable {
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

  const TicketItemModel({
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

class TicketListModel extends Equatable {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
  final List<TicketItemModel> items;

  const TicketListModel({
    this.currentPage = 1,
    this.perPage = 10,
    this.total = 0,
    this.lastPage = 1,
    this.items = const [],
  });

  bool get hasMore => currentPage < lastPage;

  @override
  List<Object?> get props => [currentPage, perPage, total, lastPage, items];
}

