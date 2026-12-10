import 'package:dio/dio.dart';
import 'package:komtim_partner/core/data/apiservice/constat_endpoint.dart';
import 'package:komtim_partner/core/data/apiservice/dio_client.dart';
import 'package:komtim_partner/core/data/apiservice/dio_response_parser.dart';
import 'package:komtim_partner/core/data/datasources/remote/komship_partner_id_resolver.dart';
import 'package:komtim_partner/core/data/models/awb_history_response.dart';
import 'package:komtim_partner/core/data/models/customer_service_response.dart';
import 'package:komtim_partner/core/data/models/partner_sla_response.dart';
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
  Future<PartnerSlaResponse> getPartnerSla(String awb);
  Future<bool> getIsTrackingSales();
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
    try {
      final response = await client.get(
        Endpoints.komshipTicketList,
        queryParameters: params.toQueryParameters(),
      );
      if (_isNoDataResponse(response.data)) {
        return const TicketListResponse();
      }
      _throwIfNonMetaError(response.data, 'Gagal mengambil daftar kendala');
      return responseParser.parseResponse<TicketListResponse>(
        response,
        (json) => TicketListResponse.fromJson(json),
      );
    } on DioException catch (e) {
      if (_isNoDataResponse(e.response?.data)) {
        return const TicketListResponse();
      }
      rethrow;
    }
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
    final partnerId = await partnerIdResolver.resolveFromKomshipProfile();
    final response =
        await client.get(Endpoints.komshipCustomerServices(partnerId));
    final body = response.data;
    // Endpoint customer-services dari BE mengembalikan `"status": "failed"`
    // walau `"code": 200` dan `"data"` berisi List valid, jadi validasi
    // berdasarkan `code == 200` dan `data is List`.
    if (body is Map) {
      final code = body['code'];
      final isSuccessCode = code == 200 || code == '200';
      if (!isSuccessCode || body['data'] is! List) {
        _throwIfNonMetaError(
          body,
          'Gagal mengambil daftar customer service',
        );
      }
    }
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
    final response = await client.post(
      Endpoints.komshipCheckAwb,
      data: {'awb': awb},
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

  @override
  Future<PartnerSlaResponse> getPartnerSla(String awb) async {
    try {
      final response = await client.get(Endpoints.komshipPartnerSla(awb));
      final body = response.data;
      if (body is Map) {
        final code = body['code'];
        final status = body['status']?.toString().trim().toLowerCase();
        if ((code is int && code >= 400) ||
            (status != null && status != 'success') ||
            body['data'] == null) {
          return const PartnerSlaResponse();
        }
      }
      return responseParser.parseResponse<PartnerSlaResponse>(
        response,
        (json) => PartnerSlaResponse.fromJson(json),
      );
    } on DioException {
      return const PartnerSlaResponse();
    }
  }

  @override
  Future<bool> getIsTrackingSales() async {
    final response = await client.get(Endpoints.komshipIsTrackingSales);
    return responseParser.parseResponse<bool>(
      response,
      (json) {
        if (json is! Map) return false;
        final value = json['is_tracking_sales'];
        if (value is bool) return value;
        if (value is num) return value != 0;
        if (value is String) {
          final normalized = value.trim().toLowerCase();
          return normalized == 'true' || normalized == '1';
        }
        return false;
      },
    );
  }

  bool _isNoDataResponse(dynamic body) {
    if (body is! Map) return false;
    final message = body['message']?.toString().trim().toLowerCase();
    return message == 'no data';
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

