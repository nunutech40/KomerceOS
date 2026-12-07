import 'package:komtim_partner/core/data/apiservice/constat_endpoint.dart';
import 'package:komtim_partner/core/data/apiservice/dio_client.dart';
import 'package:komtim_partner/core/data/apiservice/dio_response_parser.dart';
import 'package:komtim_partner/core/data/datasources/remote/komship_partner_id_resolver.dart';
import 'package:komtim_partner/core/data/models/awb_history_response.dart';
import 'package:komtim_partner/core/data/models/customer_service_response.dart';
import 'package:komtim_partner/core/data/models/shipment_response.dart';
import 'package:komtim_partner/core/data/models/ticket_count_response.dart';
import 'package:komtim_partner/core/data/models/ticket_detail_response.dart';
import 'package:komtim_partner/core/data/models/ticket_list_response.dart';
import 'package:komtim_partner/core/data/models/ticket_type_response.dart';
import 'package:komtim_partner/core/domain/entities/ticket_list_model.dart';

abstract class KendalaRemoteDataSource {
  Future<TicketCountResponse> getTicketCount();
  Future<TicketListResponse> getTicketList(TicketListParams params);
  Future<List<TicketTypeResponse>> getTicketTypes();
  Future<List<ShipmentResponse>> getShipments();
  Future<List<CustomerServiceResponse>> getCustomerServices();
  Future<TicketDetailResponse> getTicketDetail(int ticketId);
  Future<AwbCheckResponse> checkAwb(String awb);
}

class KendalaRemoteDataSourceImpl implements KendalaRemoteDataSource {
  final DioClient client;
  final DioResponseParser responseParser;
  final KomshipPartnerIdResolver partnerIdResolver;

  KendalaRemoteDataSourceImpl({
    required this.client,
    required this.responseParser,
    required this.partnerIdResolver,
  });

  @override
  Future<TicketCountResponse> getTicketCount() async {
    final response = await client.get(Endpoints.komshipTicketCount);
    _throwIfNonMetaError(response.data, 'Gagal mengambil summary kendala');
    return responseParser.parseResponse<TicketCountResponse>(
      response,
      (json) => TicketCountResponse.fromJson(json),
    );
  }

  @override
  Future<TicketListResponse> getTicketList(TicketListParams params) async {
    final response = await client.get(
      Endpoints.komshipTicketList,
      queryParameters: params.toQueryParameters(),
    );
    _throwIfNonMetaError(response.data, 'Gagal mengambil daftar kendala');
    return responseParser.parseResponse<TicketListResponse>(
      response,
      (json) => TicketListResponse.fromJson(json),
    );
  }

  @override
  Future<List<TicketTypeResponse>> getTicketTypes() async {
    final response = await client.get(Endpoints.komshipTicketTypeList);
    _throwIfNonMetaError(response.data, 'Gagal mengambil daftar jenis tiket');
    return responseParser.parseResponse<List<TicketTypeResponse>>(
      response,
      (json) {
        if (json is! List) return const [];
        return json
            .whereType<Map>()
            .map(TicketTypeResponse.fromJson)
            .where((e) => e.id > 0 && e.name.trim().isNotEmpty)
            .toList();
      },
    );
  }

  @override
  Future<List<ShipmentResponse>> getShipments() async {
    final response = await client.get(Endpoints.komshipShipments);
    _throwIfNonMetaError(response.data, 'Gagal mengambil daftar ekspedisi');
    return responseParser.parseResponse<List<ShipmentResponse>>(
      response,
      (json) {
        if (json is! List) return const [];
        return json
            .whereType<Map>()
            .map(ShipmentResponse.fromJson)
            .where((e) => e.shippingName.trim().isNotEmpty)
            .toList();
      },
    );
  }

  @override
  Future<List<CustomerServiceResponse>> getCustomerServices() async {
    final partnerId = await partnerIdResolver.resolve();
    final response =
        await client.get(Endpoints.komshipCustomerServices(partnerId));
    _throwIfNonMetaError(
      response.data,
      'Gagal mengambil daftar customer service',
    );
    return responseParser.parseResponse<List<CustomerServiceResponse>>(
      response,
      (json) {
        if (json is! List) return const [];
        return json
            .whereType<Map>()
            .map(CustomerServiceResponse.fromJson)
            .where((e) =>
                e.id > 0 && e.name.trim().isNotEmpty && e.deletedAt == null)
            .toList();
      },
    );
  }

  @override
  Future<TicketDetailResponse> getTicketDetail(int ticketId) async {
    final response =
        await client.get(Endpoints.komshipTicketDetail(ticketId));
    _throwIfNonMetaError(response.data, 'Gagal mengambil detail kendala');
    return responseParser.parseResponse<TicketDetailResponse>(
      response,
      (json) => TicketDetailResponse.fromJson(json),
    );
  }

  @override
  Future<AwbCheckResponse> checkAwb(String awb) async {
    final response = await client.get(
      Endpoints.komshipCheckAwb,
      queryParameters: {'awb': awb},
    );
    _throwIfNonMetaError(
      response.data,
      'Gagal mengambil riwayat perjalanan',
    );
    return responseParser.parseResponse<AwbCheckResponse>(
      response,
      (json) => AwbCheckResponse.fromJson(json),
    );
  }

  void _throwIfNonMetaError(dynamic body, String fallbackMessage) {
    if (body is Map && body['meta'] == null) {
      final status = body['status'];
      final code = body['code'];
      final isErrorStatus = status == false ||
          (status is String && status.toLowerCase() != 'success');
      final isErrorCode = code is int && code >= 400;
      if (isErrorStatus || isErrorCode) {
        final message = body['message']?.toString().trim();
        throw Exception(
          (message == null || message.isEmpty) ? fallbackMessage : message,
        );
      }
    }
  }
}

