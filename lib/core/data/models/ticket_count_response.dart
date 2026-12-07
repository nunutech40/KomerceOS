import 'package:equatable/equatable.dart';
import 'package:komtim_partner/core/domain/entities/ticket_count_model.dart';

class TicketCountResponse extends Equatable {
  final int perluTindakLanjut;
  final int belumDiproses;
  final int sedangDiproses;
  final int ticketFinished;
  final int orderSuccess;

  const TicketCountResponse({
    this.perluTindakLanjut = 0,
    this.belumDiproses = 0,
    this.sedangDiproses = 0,
    this.ticketFinished = 0,
    this.orderSuccess = 0,
  });

  factory TicketCountResponse.fromJson(dynamic jsonData) {
    final map = jsonData is Map
        ? Map<String, dynamic>.from(jsonData)
        : <String, dynamic>{};
    final rawSelesai = map['selesai'];
    final selesaiMap = rawSelesai is Map
        ? Map<String, dynamic>.from(rawSelesai)
        : <String, dynamic>{};

    return TicketCountResponse(
      perluTindakLanjut: _parseInt(map['perlu_tindak_lanjut']),
      belumDiproses: _parseInt(map['belum_diproses']),
      sedangDiproses: _parseInt(map['sedang_diproses']),
      ticketFinished: _parseInt(selesaiMap['ticket_finished']),
      orderSuccess: _parseInt(selesaiMap['order_success']),
    );
  }

  Map<String, dynamic> toJson() => {
        'perlu_tindak_lanjut': perluTindakLanjut,
        'belum_diproses': belumDiproses,
        'sedang_diproses': sedangDiproses,
        'selesai': {
          'ticket_finished': ticketFinished,
          'order_success': orderSuccess,
        },
      };

  TicketCountModel toEntity() {
    return TicketCountModel(
      perluTindakLanjut: perluTindakLanjut,
      belumDiproses: belumDiproses,
      sedangDiproses: sedangDiproses,
      ticketFinished: ticketFinished,
      orderSuccess: orderSuccess,
    );
  }

  @override
  List<Object?> get props => [
        perluTindakLanjut,
        belumDiproses,
        sedangDiproses,
        ticketFinished,
        orderSuccess,
      ];
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

