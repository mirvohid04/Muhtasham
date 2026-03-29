import 'package:dio/dio.dart';
import '../../super_admin/services_s/token_service.dart';
import '../models/promation_model.dart';
import '../models/promation_models.dart';

class PromotionService {
  static const String _base = 'https://wai-nonappropriable-hamza.ngrok-free.dev';

  static Dio? _dio;

  static Dio _getDio() {
    if (_dio == null) {
      _dio = Dio(BaseOptions(
        baseUrl: _base,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          // MANA BU QATOR NGROK OGOHLANTIRISHINI OLIB TASHLAYDI:
          'ngrok-skip-browser-warning': 'true',
        },
      ));

      // Interceptor qo'shamiz (token avtomatik qo'shiladi)
      _dio!.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenService.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          // Har ehtimolga qarshi request headerlariga ham qo'shib qo'yamiz
          options.headers['ngrok-skip-browser-warning'] = 'true';

          print('📤 Request: ${options.method} ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('📥 Response: ${response.statusCode}');
          return handler.next(response);
        },
        onError: (error, handler) {
          print('❌ Error: ${error.message}');
          return handler.next(error);
        },
      ));
    }
    return _dio!;
  }

  static void _check(Response response) {
    if (response.statusCode == null ||
        response.statusCode! < 200 ||
        response.statusCode! >= 300) {
      throw Exception('Xato [${response.statusCode}]: ${response.data}');
    }
  }

// promation_service.dart - getPromotions metodini yangilang

  static Future<PromationModels> getPromotions({
    int page = 0,
    int size = 10,
    String sort = 'createdAt,desc',
  }) async {
    try {
      final response = await _getDio().get(
        '/api/v1/admin/promotions',
        queryParameters: {
          'page': page,
          'size': size,
          'sort': sort,
        },
      );
      _check(response);

      print('=== API RESPONSE ===');
      print(response.data);

      return PromationModels.fromJson(response.data);

    } on DioException catch (e) {
      print('❌ DioError: ${e.message}');
      print('Response data: ${e.response?.data}');
      throw Exception('Network error: ${e.message}');
    }
  }

  // ── GET /api/v1/admin/promotions/{id} ────────────────────────────────────
  static Future<Promotion> getPromotion(String id) async {
    try {
      final response = await _getDio().get('/api/v1/admin/promotions/$id');
      _check(response);
      return Promotion.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // ── POST /api/v1/admin/promotions ────────────────────────────────────────
  static Future<Promotion> createPromotion({
    required String title,
    double? discountPercentage,
    double? fixedDiscountAmount,
    String? startDate,
    String? endDate,
  }) async {
    final body = <String, dynamic>{
      'title': title,
    };

    // Faqat bitta chegirma turini jo'natish
    if (discountPercentage != null && discountPercentage > 0) {
      body['discountPercentage'] = discountPercentage;
    } else if (fixedDiscountAmount != null && fixedDiscountAmount > 0) {
      body['fixedDiscountAmount'] = fixedDiscountAmount;
    } else {
      throw Exception('Hech bo\'lmaganda bitta chegirma turi ko\'rsatilishi kerak');
    }

    if (startDate != null && startDate.isNotEmpty) {
      body['startDate'] = startDate;
    }
    if (endDate != null && endDate.isNotEmpty) {
      body['endDate'] = endDate;
    }

    try {
      final response = await _getDio().post(
        '/api/v1/admin/promotions',
        data: body,
      );
      _check(response);
      return Promotion.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Create promotion error: ${e.message}');
    }
  }

  // ── PUT /api/v1/admin/promotions/{id} ────────────────────────────────────
  static Future<Promotion> updatePromotion(
      String id, {
        required String title,
        double? discountPercentage,
        double? fixedDiscountAmount,
        String? startDate,
        String? endDate,
      }) async {
    final body = <String, dynamic>{
      'title': title,
    };

    // Faqat bitta chegirma turini jo'natish
    if (discountPercentage != null && discountPercentage > 0) {
      body['discountPercentage'] = discountPercentage;
    } else if (fixedDiscountAmount != null && fixedDiscountAmount > 0) {
      body['fixedDiscountAmount'] = fixedDiscountAmount;
    }

    if (startDate != null && startDate.isNotEmpty) {
      body['startDate'] = startDate;
    }
    if (endDate != null && endDate.isNotEmpty) {
      body['endDate'] = endDate;
    }

    try {
      final response = await _getDio().put(
        '/api/v1/admin/promotions/$id',
        data: body,
      );
      _check(response);
      return Promotion.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception('Update promotion error: ${e.message}');
    }
  }

  // ── DELETE /api/v1/admin/promotions/{id} ─────────────────────────────────
  static Future<void> deletePromotion(String id) async {
    try {
      final response = await _getDio().delete('/api/v1/admin/promotions/$id');
      _check(response);
    } on DioException catch (e) {
      throw Exception('Delete promotion error: ${e.message}');
    }
  }


  static Future<Promotion?> toggleStatus(String id, {required bool active}) async {
    try {
      final response = await _getDio().patch(
        '/api/v1/admin/promotions/$id/status',
        queryParameters: {'active': active},
      );

      _check(response);

      // AGAR JAVOB MAP BO'LSA MODELGA O'GIRAMIZ
      if (response.data is Map<String, dynamic>) {
        return Promotion.fromJson(response.data);
      }

      // AGAR JAVOB ODDIY STRING BO'LSA (MASALAN "OK"), NULL YOKI BO'SH MODEL QAYTARAMIZ
      print("Server javobi matn ko'rinishida keldi: ${response.data}");
      return null;

    } on DioException catch (e) {
      print('❌ Serverdan kelgan xato: ${e.response?.data}');
      throw Exception('Toggle status error: ${e.response?.data?['message'] ?? e.message}');
    }
  }



  // ── PATCH /api/v1/admin/promotions/{id}/assign-products ──────────────────
  static Future<void> assignProducts(
      String id,
      List<String> productIds,
      ) async {
    try {
      final response = await _getDio().patch(
        '/api/v1/admin/promotions/$id/assign-products',
        data: productIds,
      );

      print('✅ Assign response: ${response.data}'); // serverdan nima kelishini ko'ring

      // Promotion.fromJson ni OLIB TASHLANG — void qaytaradi
    } on DioException catch (e) {
      print("Xato tafsiloti: ${e.response?.data}");
      throw Exception('Assign products error: ${e.response?.data ?? e.message}');
    }
  }

  // ── GET /api/v1/admin/promotions/{id}/products ───────────────────────────
  static Future<List<dynamic>> getPromotionProducts(String id) async {
    try {
      final response = await _getDio().get(
        '/api/v1/admin/promotions/$id/products',
      );
      _check(response);
      return response.data as List;
    } on DioException catch (e) {
      throw Exception('Get products error: ${e.message}');
    }
  }
}