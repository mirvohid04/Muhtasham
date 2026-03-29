import 'dart:convert';
import 'package:dio/dio.dart';
import '../../super_admin/services_s/token_service.dart';
import '../models/product_model.dart';

class ProductService {
  static const String _baseUrl =
      'https://wai-nonappropriable-hamza.ngrok-free.dev';
  static const String _productsPath = '/api/v1/admin/products';

  Dio _dio() => Dio(BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 60),
    validateStatus: (_) => true, // barcha statuslarni o'zimiz handle qilamiz
    headers: {'ngrok-skip-browser-warning': 'true'},
  ));

  Future<String?> _token() => TokenService.getAccessToken();

  void _check(Response r) {
    final body = r.data;
    if (r.statusCode != null && r.statusCode! >= 400) {
      final msg = (body is Map) ? body['message'] : 'Server xatoligi: ${r.statusCode}';
      throw Exception(msg ?? 'Server xatoligi: ${r.statusCode}');
    }
    if (body is Map && body['success'] == false) {
      throw Exception(body['message'] ?? 'Xatolik yuz berdi');
    }
  }

  // ── GET ───────────────────────────────────
  Future<ProductModel> getAllProducts({
    int page = 0,
    int size = 10,
    String? search,
    String? categoryId,
    String? sortBy = 'createdAt',
    String? sortOrder = 'desc',
  }) async {
    final token = await _token();
    final params = <String, dynamic>{
      'page': page,
      'size': size,
      'sortBy': sortBy,
      'sortOrder': sortOrder,
    };
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (categoryId != null && categoryId.isNotEmpty) params['categoryId'] = categoryId;

    final r = await _dio().get(
      _productsPath,
      queryParameters: params,
      options: Options(headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }),
    );
    _check(r);
    return ProductModel.fromJson(r.data);
  }

  // ── POST ──────────────────────────────────
  // Swagger bo'yicha:
  //   data  → { name, description, price, unit, categoryIds: [id] }
  //   file  → rasm (bitta)
  Future<ProductModel> createProduct({
    required Map<String, dynamic> productData,
    MultipartFile? image,
  }) async {
    final token = await _token();

    print('CREATE → sending: ${json.encode(productData)}');

    final formData = FormData();

    // "data" → Content-Type: application/json
    formData.files.add(MapEntry(
      'data',
      MultipartFile.fromString(
        json.encode(productData),
        contentType: DioMediaType('application', 'json'),
      ),
    ));

    // "file" → rasm
    if (image != null) {
      formData.files.add(MapEntry('file', image));
    }

    final r = await _dio().post(
      _productsPath,
      data: formData,
      options: Options(headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }),
    );

    print('CREATE → status: ${r.statusCode}');
    print('CREATE → body: ${r.data}');

    _check(r);
    return ProductModel.fromJson(r.data);
  }

  // ── PUT ───────────────────────────────────
  Future<ProductModel> updateProduct({
    required String id,
    required Map<String, dynamic> productData,
    MultipartFile? image,
  }) async {
    final token = await _token();

    final formData = FormData();

    formData.files.add(MapEntry(
      'data',
      MultipartFile.fromString(
        json.encode(productData),
        contentType: DioMediaType('application', 'json'),
      ),
    ));

    if (image != null) {
      formData.files.add(MapEntry('file', image));
    }

    final r = await _dio().put(
      '$_productsPath/$id',
      data: formData,
      options: Options(headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }),
    );

    _check(r);
    return ProductModel.fromJson(r.data);
  }

  // ── PATCH status ──────────────────────────
  Future<ProductModel> toggleProductStatus({
    required String id,
    required bool isAvailable,
  }) async {
    final token = await _token();
    final r = await _dio().patch(
      '$_productsPath/$id/status',
      data: {'isAvailable': isAvailable},
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ),
    );
    _check(r);
    return ProductModel.fromJson(r.data);
  }

  // ── DELETE ────────────────────────────────
  Future<ProductModel> deleteProduct(String id) async {
    final token = await _token();
    final r = await _dio().delete(
      '$_productsPath/$id',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    _check(r);
    return ProductModel.fromJson(r.data);
  }

  Future<ProductModel> getProductsByCategory({
    required String categoryId,
    int page = 0,
    int size = 10,
  }) =>
      getAllProducts(page: page, size: size, categoryId: categoryId);

  Future<ProductModel> searchProducts({
    required String query,
    int page = 0,
    int size = 10,
  }) =>
      getAllProducts(page: page, size: size, search: query);
}