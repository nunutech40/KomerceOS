import 'package:equatable/equatable.dart';

class TicketCountModel extends Equatable {
  final int perluTindakLanjut;
  final int belumDiproses;
  final int sedangDiproses;
  final int ticketFinished;
  final int orderSuccess;

  const TicketCountModel({
    this.perluTindakLanjut = 0,
    this.belumDiproses = 0,
    this.sedangDiproses = 0,
    this.ticketFinished = 0,
    this.orderSuccess = 0,
  });

  int get selesaiCount => ticketFinished;

  int get totalTickets =>
      perluTindakLanjut + belumDiproses + sedangDiproses + selesaiCount;

  @override
  List<Object?> get props => [
        perluTindakLanjut,
        belumDiproses,
        sedangDiproses,
        ticketFinished,
        orderSuccess,
      ];
}

