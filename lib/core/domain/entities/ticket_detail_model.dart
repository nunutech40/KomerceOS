import 'package:equatable/equatable.dart';

class ClaimReturModel extends Equatable {
  final int? statusClaim;
  final String? notes;

  const ClaimReturModel({
    this.statusClaim,
    this.notes,
  });

  @override
  List<Object?> get props => [statusClaim, notes];
}

class TicketDetailModel extends Equatable {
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
  final ClaimReturModel? claimRetur;

  const TicketDetailModel({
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

