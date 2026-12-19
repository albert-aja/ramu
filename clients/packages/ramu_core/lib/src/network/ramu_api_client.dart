import 'package:dio/dio.dart';

import '../config/ramu_env.dart';
import '../config/ramu_supabase.dart';
import '../enums/ramu_enums.dart';
import '../models/api_response.dart';
import '../models/health_response.dart';
import '../models/inventory_dto.dart';
import '../models/kds_dto.dart';
import '../models/loyalty_dto.dart';
import '../models/menu_dto.dart';
import '../models/order_dto.dart';
import '../models/outlet_dto.dart';
import '../models/payment_dto.dart';
import '../models/promo_dto.dart';
import '../models/reservation_dto.dart';
import '../models/table_dto.dart';
import '../models/user_profile_dto.dart';
import 'auth_token_interceptor.dart';

class RamuApiException implements Exception {
  const RamuApiException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => '$code: $message';
}

class RamuApiClient {
  RamuApiClient({
    required RamuEnv env,
    Dio? dio,
    AccessTokenProvider? tokenProvider,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: env.apiBaseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {'Content-Type': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(
      AuthTokenInterceptor(
        tokenProvider: tokenProvider ?? RamuSupabase.currentAccessToken,
      ),
    );
  }

  final Dio _dio;

  Dio get dio => _dio;

  T _unwrap<T>(
    Response<Map<String, dynamic>> response,
    T Function(Object? raw) fromJsonData,
  ) {
    final body = response.data;
    if (body == null) {
      throw const RamuApiException('EMPTY_RESPONSE', 'Empty API response');
    }
    final envelope = ApiResponse<T>.fromJson(body, fromJsonData);
    if (!envelope.success || envelope.data == null) {
      throw RamuApiException(
        envelope.error?.code ?? 'API_ERROR',
        envelope.error?.message ?? 'Request failed',
      );
    }
    return envelope.data as T;
  }

  T? _unwrapNullable<T>(
    Response<Map<String, dynamic>> response,
    T Function(Object? raw) fromJsonData,
  ) {
    final body = response.data;
    if (body == null) {
      throw const RamuApiException('EMPTY_RESPONSE', 'Empty API response');
    }
    final envelope = ApiResponse<T>.fromJson(body, fromJsonData);
    if (!envelope.success) {
      throw RamuApiException(
        envelope.error?.code ?? 'API_ERROR',
        envelope.error?.message ?? 'Request failed',
      );
    }
    return envelope.data;
  }

  Never _rethrowDio(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final err = data['error'];
      if (err is Map<String, dynamic>) {
        throw RamuApiException(
          (err['code'] as String?) ?? 'HTTP_${e.response?.statusCode ?? 0}',
          (err['message'] as String?) ?? (e.message ?? 'Request failed'),
        );
      }
    }
    throw RamuApiException(
      'NETWORK_ERROR',
      e.message ?? 'Network request failed',
    );
  }

  Future<HealthResponse> checkHealth() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/health');
      return _unwrap(
        response,
        (raw) => HealthResponse.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<DevTokenResponseDto> devLogin(String email) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/public/dev-token',
        data: <String, dynamic>{'email': email.trim()},
      );
      return _unwrap(
        response,
        (raw) => DevTokenResponseDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<MeResponseDto> fetchMe() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/me');
      return _unwrap(
        response,
        (raw) => MeResponseDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<OutletDto>> fetchOutlets() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/public/outlets');
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => OutletDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<OutletMenuDto> fetchOutletMenu(String outletId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/public/outlets/$outletId/menu',
      );
      return _unwrap(
        response,
        (raw) => OutletMenuDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<DiningTableDto>> fetchOutletTables(String outletId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/public/outlets/$outletId/tables',
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => DiningTableDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<OrderDetailDto> createPosOrder(
    CreateOrderPayload payload, {
    required String idempotencyKey,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/pos/orders',
        data: payload.toJson(),
        options: Options(headers: <String, dynamic>{
          'Idempotency-Key': idempotencyKey,
        }),
      );
      return _unwrap(
        response,
        (raw) => OrderDetailDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<OrderDto>> fetchPosOrders(
    String outletId, {
    OrderStatus? status,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/pos/outlets/$outletId/orders',
        queryParameters: <String, dynamic>{
          if (status != null) 'status': status.wireValue,
        },
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => OrderDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<OrderDetailDto> getPosOrder(String orderId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/pos/orders/$orderId',
      );
      return _unwrap(
        response,
        (raw) => OrderDetailDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<OrderDto> voidPosOrder(
    String orderId, {
    required String managerPin,
    required String reason,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/pos/orders/$orderId/void',
        data: <String, dynamic>{
          'managerPin': managerPin,
          'reason': reason,
        },
      );
      return _unwrap(
        response,
        (raw) => OrderDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<CashSessionDto?> getActiveCashSession(String outletId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/pos/cash-sessions/active',
        queryParameters: <String, dynamic>{'outletId': outletId},
      );
      return _unwrapNullable(
        response,
        (raw) => CashSessionDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<CashSessionDto> openCashSession({
    required String outletId,
    required double openingFloat,
    String? notes,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/pos/cash-sessions/open',
        data: <String, dynamic>{
          'outletId': outletId,
          'openingFloat': openingFloat,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      return _unwrap(
        response,
        (raw) => CashSessionDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<CashSessionDto> closeCashSession({
    required String sessionId,
    required double actualCash,
    String? notes,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/pos/cash-sessions/$sessionId/close',
        data: <String, dynamic>{
          'actualCash': actualCash,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      return _unwrap(
        response,
        (raw) => CashSessionDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<PaymentCaptureResultDto> capturePayment({
    required String orderId,
    required String idempotencyKey,
    required List<PaymentLegPayload> payments,
    String? cashSessionId,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/pos/orders/$orderId/payments/capture',
        data: <String, dynamic>{
          if (cashSessionId != null) 'cashSessionId': cashSessionId,
          'payments': payments.map((e) => e.toJson()).toList(),
        },
        options: Options(headers: <String, dynamic>{
          'Idempotency-Key': idempotencyKey,
        }),
      );
      return _unwrap(
        response,
        (raw) => PaymentCaptureResultDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<InventoryItemDto>> fetchPosInventoryItems() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/pos/inventory-items',
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => InventoryItemDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<void> logWaste({
    required String outletId,
    required String inventoryItemId,
    required double qty,
    required String reason,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/pos/inventory/waste',
        data: <String, dynamic>{
          'outletId': outletId,
          'inventoryItemId': inventoryItemId,
          'qty': qty,
          'reason': reason.trim(),
        },
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<KdsTicketDto>> fetchKdsQueue(
    String outletId, {
    PrepStation? station,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/kds/outlets/$outletId/queue',
        queryParameters: <String, dynamic>{
          if (station != null) 'station': station.wireValue,
        },
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => KdsTicketDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<KdsStatusUpdateDto> advanceKdsItemStatus(
    String orderItemId,
    KdsStatus targetStatus,
  ) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/kds/items/$orderItemId/status',
        data: <String, dynamic>{'kdsStatus': targetStatus.wireValue},
      );
      return _unwrap(
        response,
        (raw) => KdsStatusUpdateDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<PromoDto>> fetchPromos({String? outletId}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/public/promos',
        queryParameters: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
        },
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => PromoDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<RewardDto>> fetchPublicRewards() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/public/rewards');
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => RewardDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<CustomerLoyaltyDto> fetchCustomerLoyalty({
    int page = 1,
    int size = 20,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/customer/loyalty',
        queryParameters: <String, dynamic>{'page': page, 'size': size},
      );
      return _unwrap(
        response,
        (raw) => CustomerLoyaltyDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<CustomerCouponDto> redeemReward(String rewardId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/customer/rewards/$rewardId/redeem',
      );
      return _unwrap(
        response,
        (raw) => CustomerCouponDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<OrderDetailDto> createCustomerOrder(
    CreateOrderPayload payload, {
    required String idempotencyKey,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/customer/orders',
        data: payload.toJson(),
        options: Options(headers: <String, dynamic>{
          'Idempotency-Key': idempotencyKey,
        }),
      );
      return _unwrap(
        response,
        (raw) => OrderDetailDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<OrderDto>> fetchCustomerOrders() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/customer/orders');
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => OrderDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<OrderDetailDto> getCustomerOrder(String orderId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/customer/orders/$orderId',
      );
      return _unwrap(
        response,
        (raw) => OrderDetailDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<ReservationDto> createCustomerReservation(
    CreateReservationPayload payload,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/customer/reservations',
        data: payload.toJson(),
      );
      return _unwrap(
        response,
        (raw) => ReservationDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<ReservationDto>> fetchCustomerReservations() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/customer/reservations',
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => ReservationDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }
}
