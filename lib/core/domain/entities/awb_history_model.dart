import 'package:equatable/equatable.dart';

class AwbHistoryItemModel extends Equatable {
  final String date;
  final String desc;
  final String code;
  final String status;
  final int sendWa;
  final String? type;
  final String? notes;
  final String? proofImage;
  final List<String> proofImages;

  const AwbHistoryItemModel({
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

  String? get firstProofUrl {
    if (proofImage != null && proofImage!.trim().isNotEmpty) {
      return proofImage!.trim();
    }
    if (proofImages.isNotEmpty) {
      return proofImages.first;
    }
    return null;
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

class AwbCheckModel extends Equatable {
  final String airwayBill;
  final String? shippingIcon;
  final int countStuckDay;
  final List<AwbHistoryItemModel> history;

  const AwbCheckModel({
    this.airwayBill = '',
    this.shippingIcon,
    this.countStuckDay = 0,
    this.history = const [],
  });

  @override
  List<Object?> get props => [
        airwayBill,
        shippingIcon,
        countStuckDay,
        history,
      ];
}

