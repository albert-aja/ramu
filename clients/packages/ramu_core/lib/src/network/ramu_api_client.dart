import 'package:dio/dio.dart';

import '../config/ramu_env.dart';
import '../config/ramu_supabase.dart';
import '../enums/ramu_enums.dart';
import '../models/admin_inventory_dto.dart';
import '../models/api_response.dart';
import '../models/audit_dto.dart';
import '../models/finance_dto.dart';
import '../models/health_response.dart';
import '../models/hr_dto.dart';
import '../models/inventory_dto.dart';
import '../models/kds_dto.dart';
import '../models/loyalty_dto.dart';
import '../models/menu_dto.dart';
import '../models/order_dto.dart';
import '../models/outlet_dto.dart';
import '../models/payment_dto.dart';
import '../models/pickup_board_dto.dart';
import '../models/promo_dto.dart';
import '../models/reservation_dto.dart';
import '../models/table_dto.dart';
import '../models/table_qr_dto.dart';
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

  // --- Back-Office Admin APIs ---

  Future<List<OutletDto>> fetchAdminOutlets() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/admin/outlets');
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

  Future<void> updateOutletMenuAvailability({
    required String outletId,
    required String menuItemId,
    required bool isAvailable,
    double? priceOverride,
  }) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        '/admin/outlets/$outletId/menu-items/$menuItemId/availability',
        data: <String, dynamic>{
          'isAvailable': isAvailable,
          'priceOverride': priceOverride,
        },
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<void> setDailyCap({
    required String outletId,
    required String menuItemId,
    required int portionsLeft,
  }) async {
    try {
      await _dio.put<Map<String, dynamic>>(
        '/admin/outlets/$outletId/menu-items/$menuItemId/daily-cap',
        data: <String, dynamic>{'portionsLeft': portionsLeft},
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<void> removeDailyCap({
    required String outletId,
    required String menuItemId,
  }) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '/admin/outlets/$outletId/menu-items/$menuItemId/daily-cap',
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<void> createMenuItem({
    required String categoryId,
    required String sku,
    required String name,
    required double basePrice,
    String? description,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/admin/menu/items',
        data: <String, dynamic>{
          'categoryId': categoryId,
          'sku': sku.trim(),
          'name': name.trim(),
          'basePrice': basePrice,
          if (description != null && description.trim().isNotEmpty)
            'description': description.trim(),
          'isActive': true,
        },
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<InventoryItemDto>> fetchAdminInventoryItems() async {
    try {
      final response =
          await _dio.get<Map<String, dynamic>>('/admin/inventory-items');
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

  Future<InventoryItemDto> createInventoryItem({
    required String sku,
    required String name,
    required String itemType,
    required String unit,
    required double reorderPoint,
    required double unitCost,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/inventory-items',
        data: <String, dynamic>{
          'sku': sku.trim(),
          'name': name.trim(),
          'itemType': itemType,
          'unit': unit,
          'reorderPoint': reorderPoint,
          'unitCost': unitCost,
          'isActive': true,
        },
      );
      return _unwrap(
        response,
        (raw) => InventoryItemDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<OutletStockDto>> fetchOutletInventory(String outletId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/outlets/$outletId/inventory',
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => OutletStockDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<OutletStockDto> adjustInventory({
    required String outletId,
    required String inventoryItemId,
    required double qtyDelta,
    required String reason,
    required String managerPin,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/inventory/adjustments',
        data: <String, dynamic>{
          'outletId': outletId,
          'inventoryItemId': inventoryItemId,
          'qtyDelta': qtyDelta,
          'reason': reason.trim(),
          'managerPin': managerPin.trim(),
        },
      );
      return _unwrap(
        response,
        (raw) => OutletStockDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<RecipeItemDto>> fetchRecipes({
    String? menuItemId,
    String? modifierOptionId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/menu/recipes',
        queryParameters: <String, dynamic>{
          if (menuItemId != null) 'menuItemId': menuItemId,
          if (modifierOptionId != null) 'modifierOptionId': modifierOptionId,
        },
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => RecipeItemDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<RecipeItemDto> createRecipe({
    String? menuItemId,
    String? modifierOptionId,
    required String inventoryItemId,
    required double qtyRequired,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/menu/recipes',
        data: <String, dynamic>{
          if (menuItemId != null) 'menuItemId': menuItemId,
          if (modifierOptionId != null) 'modifierOptionId': modifierOptionId,
          'inventoryItemId': inventoryItemId,
          'qtyRequired': qtyRequired,
        },
      );
      return _unwrap(
        response,
        (raw) => RecipeItemDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<void> deleteRecipe(String recipeId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/admin/menu/recipes/$recipeId');
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<SupplierDto>> fetchSuppliers() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/admin/suppliers');
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => SupplierDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<SupplierDto> createSupplier({
    required String name,
    String? contactName,
    String? phone,
    String? email,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/suppliers',
        data: <String, dynamic>{
          'name': name.trim(),
          if (contactName != null && contactName.trim().isNotEmpty)
            'contactName': contactName.trim(),
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
          'isActive': true,
        },
      );
      return _unwrap(
        response,
        (raw) => SupplierDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<PurchaseOrderDto>> fetchPurchaseOrders({
    String? outletId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/purchase-orders',
        queryParameters: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
        },
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => PurchaseOrderDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<PurchaseOrderDto> createPurchaseOrder({
    required String outletId,
    required String supplierId,
    required String inventoryItemId,
    required double qtyOrdered,
    required double unitCost,
    String? notes,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/purchase-orders',
        data: <String, dynamic>{
          'outletId': outletId,
          'supplierId': supplierId,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
          'items': [
            <String, dynamic>{
              'inventoryItemId': inventoryItemId,
              'qtyOrdered': qtyOrdered,
              'unitCost': unitCost,
            },
          ],
        },
      );
      return _unwrap(
        response,
        (raw) => PurchaseOrderDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<PurchaseOrderDto> receivePurchaseOrder(String id) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/purchase-orders/$id/receive',
      );
      return _unwrap(
        response,
        (raw) => PurchaseOrderDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<StockTransferDto>> fetchStockTransfers({
    String? outletId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/stock-transfers',
        queryParameters: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
        },
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => StockTransferDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<StockTransferDto> createStockTransfer({
    required String fromOutletId,
    required String toOutletId,
    required String inventoryItemId,
    required double qty,
    String? notes,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/stock-transfers',
        data: <String, dynamic>{
          'fromOutletId': fromOutletId,
          'toOutletId': toOutletId,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
          'items': [
            <String, dynamic>{
              'inventoryItemId': inventoryItemId,
              'qty': qty,
            },
          ],
        },
      );
      return _unwrap(
        response,
        (raw) => StockTransferDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<StockTransferDto> shipStockTransfer(String id) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/stock-transfers/$id/ship',
      );
      return _unwrap(
        response,
        (raw) => StockTransferDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<StockTransferDto> receiveStockTransfer(String id) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/stock-transfers/$id/receive',
      );
      return _unwrap(
        response,
        (raw) => StockTransferDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<StaffProfileDto>> fetchStaff({String? outletId}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/staff',
        queryParameters: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
        },
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => StaffProfileDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<StaffProfileDto> createStaff({
    String? outletId,
    required String fullName,
    required String email,
    required String role,
    required String payType,
    required double payRate,
    String? pin,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/staff',
        data: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
          'fullName': fullName.trim(),
          'email': email.trim(),
          'role': role,
          'payType': payType,
          'payRate': payRate,
          if (pin != null && pin.trim().isNotEmpty) 'pin': pin.trim(),
          'isActive': true,
        },
      );
      return _unwrap(
        response,
        (raw) => StaffProfileDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<StaffShiftDto>> fetchShifts({
    String? outletId,
    String? staffId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/shifts',
        queryParameters: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
          if (staffId != null) 'staffId': staffId,
        },
      );
      return _unwrap(
        response,
        (raw) => (raw! as List<dynamic>)
            .map((e) => StaffShiftDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<StaffShiftDto> createShift({
    required String staffId,
    required String outletId,
    required DateTime scheduledStart,
    required DateTime scheduledEnd,
    String? notes,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/shifts',
        data: <String, dynamic>{
          'staffId': staffId,
          'outletId': outletId,
          'scheduledStart': scheduledStart.toUtc().toIso8601String(),
          'scheduledEnd': scheduledEnd.toUtc().toIso8601String(),
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      return _unwrap(
        response,
        (raw) => StaffShiftDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<StaffShiftDto> clockInShift(String shiftId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/pos/shifts/$shiftId/clock-in',
      );
      return _unwrap(
        response,
        (raw) => StaffShiftDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<StaffShiftDto> clockOutShift(String shiftId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/pos/shifts/$shiftId/clock-out',
      );
      return _unwrap(
        response,
        (raw) => StaffShiftDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<PromoDto>> fetchAdminPromos() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/admin/promos');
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

  Future<PromoDto> createPromo({
    String? outletId,
    required String title,
    required String body,
    required DateTime startsAt,
    DateTime? endsAt,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/promos',
        data: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
          'title': title.trim(),
          'body': body.trim(),
          'startsAt': startsAt.toUtc().toIso8601String(),
          if (endsAt != null) 'endsAt': endsAt.toUtc().toIso8601String(),
          'isActive': true,
        },
      );
      return _unwrap(
        response,
        (raw) => PromoDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<void> deletePromo(String id) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/admin/promos/$id');
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<RewardDto>> fetchAdminRewards() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/admin/rewards');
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

  Future<RewardDto> createReward({
    required String code,
    required String name,
    required String rewardType,
    required int pointsCost,
    String? discountType,
    double? discountValue,
    int? stockLimit,
    int validDays = 30,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/rewards',
        data: <String, dynamic>{
          'code': code.trim(),
          'name': name.trim(),
          'rewardType': rewardType,
          'pointsCost': pointsCost,
          if (discountType != null) 'discountType': discountType,
          if (discountValue != null) 'discountValue': discountValue,
          if (stockLimit != null) 'stockLimit': stockLimit,
          'validDays': validDays,
          'isActive': true,
        },
      );
      return _unwrap(
        response,
        (raw) => RewardDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<FinanceLedgerEntryDto>> fetchFinanceLedger({
    String? outletId,
    String? entryType,
    String? fromDate,
    String? toDate,
    int page = 1,
    int size = 30,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/finance/ledger',
        queryParameters: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
          if (entryType != null) 'entryType': entryType,
          if (fromDate != null) 'fromDate': fromDate,
          if (toDate != null) 'toDate': toDate,
          'page': page,
          'size': size,
        },
      );
      return _unwrap(
        response,
        (raw) {
          final map = raw! as Map<String, dynamic>;
          final items = (map['items'] as List<dynamic>?) ?? const <dynamic>[];
          return items
              .map(
                (e) =>
                    FinanceLedgerEntryDto.fromJson(e as Map<String, dynamic>),
              )
              .toList();
        },
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<FinanceLedgerEntryDto> createFinanceLedgerEntry({
    required String outletId,
    required String entryType,
    required String category,
    required double amount,
    String? currencyCode,
    String? entryDate,
    String? description,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/admin/finance/ledger',
        data: <String, dynamic>{
          'outletId': outletId,
          'entryType': entryType,
          'category': category.trim(),
          'amount': amount,
          if (currencyCode != null) 'currencyCode': currencyCode,
          if (entryDate != null) 'entryDate': entryDate,
          if (description != null && description.trim().isNotEmpty)
            'description': description.trim(),
        },
      );
      return _unwrap(
        response,
        (raw) => FinanceLedgerEntryDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<PnlSummaryDto> fetchPnlSummary({
    String? outletId,
    required String fromDate,
    required String toDate,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/finance/pnl',
        queryParameters: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
          'fromDate': fromDate,
          'toDate': toDate,
        },
      );
      return _unwrap(
        response,
        (raw) => PnlSummaryDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<PerformanceDto> fetchPerformance({
    String? outletId,
    required String fromDate,
    required String toDate,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/finance/performance',
        queryParameters: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
          'fromDate': fromDate,
          'toDate': toDate,
        },
      );
      return _unwrap(
        response,
        (raw) => PerformanceDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<List<AuditLogDto>> fetchAuditLogs({
    String? outletId,
    String? entityType,
    String? action,
    int page = 1,
    int size = 30,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/admin/audit-logs',
        queryParameters: <String, dynamic>{
          if (outletId != null) 'outletId': outletId,
          if (entityType != null && entityType.trim().isNotEmpty)
            'entityType': entityType.trim(),
          if (action != null && action.trim().isNotEmpty)
            'action': action.trim(),
          'page': page,
          'size': size,
        },
      );
      return _unwrap(
        response,
        (raw) {
          final map = raw! as Map<String, dynamic>;
          final items = (map['items'] as List<dynamic>?) ?? const <dynamic>[];
          return items
              .map((e) => AuditLogDto.fromJson(e as Map<String, dynamic>))
              .toList();
        },
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  // --- Phase 5: Table QR & Public Pickup Status Board ---

  Future<TableQrContextDto> resolveTableQr(String qrToken) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/public/tables/qr/${qrToken.trim()}',
      );
      return _unwrap(
        response,
        (raw) => TableQrContextDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }

  Future<OrderDetailDto> createTableQrOrder(
    String qrToken,
    TableQrOrderPayload payload, {
    required String idempotencyKey,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/public/table-qr/${qrToken.trim()}/orders',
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

  Future<PickupBoardDto> fetchPickupBoard(
    String outletId, {
    FulfillmentType? fulfillmentType,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/public/outlets/$outletId/pickup-board',
        queryParameters: <String, dynamic>{
          if (fulfillmentType != null)
            'fulfillmentType': fulfillmentType.wireValue,
        },
      );
      return _unwrap(
        response,
        (raw) => PickupBoardDto.fromJson(raw! as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      _rethrowDio(e);
    }
  }
}
