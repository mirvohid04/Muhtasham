import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../super_admin/services_s/token_service.dart';
import '../models/category_model.dart';

class CategoryService {
  late final Dio _dio;

  static const String baseUrl = 'https://wai-nonappropriable-hamza.ngrok-free.dev';

  CategoryService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'ngrok-skip-browser-warning': 'true',
          'Accept': 'application/json',
        },
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: kIsWeb ? null : const Duration(seconds: 30),
        validateStatus: (status) => true,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenService.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await TokenService.deleteToken();
          }
          handler.next(error);
        },
      ),
    );
  }

  // ── HELPERS ──────────────────────────────────────────────────

  MultipartFile _dataField(CategoryItem category) {
    final jsonString = jsonEncode(category.toJson());
    return MultipartFile.fromString(
      jsonString,
      contentType: DioMediaType('application', 'json'),
    );
  }

  Future<MultipartFile?> _fileField({
    File? image,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    try {
      if (kIsWeb) {
        if (imageBytes == null || imageBytes.isEmpty) return null;
        return MultipartFile.fromBytes(
          imageBytes,
          filename: imageName ?? 'category_${DateTime.now().millisecondsSinceEpoch}.jpg',
          contentType: DioMediaType('image', 'jpeg'),
        );
      } else {
        if (image == null || !await image.exists()) return null;
        return MultipartFile.fromFile(
          image.path,
          filename: image.path.split('/').last,
          contentType: DioMediaType('image', 'jpeg'),
        );
      }
    } catch (e) {
      debugPrint('[FILE ERROR] $e');
      return null;
    }
  }

  void _checkStatus(Response response) {
    final status = response.statusCode ?? 0;
    if (status >= 400) {
      String message = 'Server xatosi ($status)';
      try {
        final data = response.data;
        if (data is Map) {
          message = data['message']?.toString() ?? data['error']?.toString() ?? message;
        }
      } catch (_) {}
      if (status == 401) throw Exception('Avtorizatsiya xatosi');
      if (status == 403) throw Exception('Ruxsat yo\'q');
      if (status == 404) throw Exception('Topilmadi');
      if (status == 409) throw Exception('Bu kategoriya allaqachon mavjud');
      if (status == 422) throw Exception('Ma\'lumotlar noto\'g\'ri: $message');
      if (status >= 500) throw Exception('Server ichki xatosi ($status)');
      throw Exception(message);
    }
  }

  // ── CRUD ──────────────────────────────────────────────────────

  Future<List<CategoryItem>> getAllCategories() async {
    try {
      final response = await _dio.get('/api/v1/admin/categories');
      _checkStatus(response);

      final categoryResponse = CategoryResponse.fromJson(response.data);

      if (categoryResponse.success != true) {
        throw Exception(categoryResponse.message ?? 'Server xatosi');
      }

      return categoryResponse.data?.content ?? [];

    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<CategoryItem> getCategoryById(String id) async {
    try {
      final response = await _dio.get('/api/v1/admin/categories/$id');
      _checkStatus(response);
      // Single item response — data ichida to'g'ridan-to'g'ri obyekt
      final data = response.data;
      if (data is Map && data.containsKey('data')) {
        return CategoryItem.fromJson(data['data']);
      }
      return CategoryItem.fromJson(data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<CategoryItem> createCategory({
    required CategoryItem category,
    File? image,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    try {
      final fileField = await _fileField(
        image: image,
        imageBytes: imageBytes,
        imageName: imageName,
      );

      final response = await _dio.post(
        '/api/v1/admin/categories',
        data: FormData.fromMap({
          'data': _dataField(category),
          if (fileField != null) 'file': fileField,
        }),
      );

      _checkStatus(response);

      final data = response.data;
      if (data is Map && data.containsKey('data')) {
        return CategoryItem.fromJson(data['data']);
      }
      return CategoryItem.fromJson(data);

    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<CategoryItem> updateCategory({
    required CategoryItem category,
    File? image,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    try {
      if (category.id == null || category.id!.isEmpty) {
        throw Exception('Kategoriya ID si topilmadi');
      }

      final fileField = await _fileField(
        image: image,
        imageBytes: imageBytes,
        imageName: imageName ?? 'category_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      final response = await _dio.put(
        '/api/v1/admin/categories/${category.id}',
        data: FormData.fromMap({
          'data': _dataField(category),
          if (fileField != null) 'file': fileField,
        }),
      );

      _checkStatus(response);

      final data = response.data;
      if (data is Map && data.containsKey('data')) {
        return CategoryItem.fromJson(data['data']);
      }
      return CategoryItem.fromJson(data);

    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      _checkStatus(await _dio.delete('/api/v1/admin/categories/$id'));
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> reorderCategories(List<CategoryItem> categories) async {
    try {
      final body = categories
          .where((c) => c.id?.isNotEmpty ?? false)
          .map((c) => {'id': c.id, 'sortOrder': c.sortOrder})
          .toList();

      if (body.isEmpty) throw Exception('Tartiblanadigan kategoriya yo\'q');

      _checkStatus(await _dio.patch('/api/v1/admin/categories/reorder', data: body));
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // ── ERROR ─────────────────────────────────────────────────────

  Exception _handleDioError(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      var message = 'Serverda xatolik';
      if (data is Map) {
        message = data['message'] ?? data['error'] ?? message;
      } else if (data is String && data.isNotEmpty) {
        message = data;
      }
      return Exception('$message (${e.response?.statusCode})');
    }

    final messages = {
      DioExceptionType.connectionTimeout: 'Aloqa vaqti tugadi',
      DioExceptionType.sendTimeout: 'So\'rov yuborish vaqti tugadi',
      DioExceptionType.receiveTimeout: 'Javob olish vaqti tugadi',
      DioExceptionType.connectionError: 'Internet bilan aloqa yo\'q',
      DioExceptionType.cancel: 'So\'rov bekor qilindi',
      DioExceptionType.badCertificate: 'SSL sertifikat xatosi',
    };

    return Exception(messages[e.type] ?? 'Kutilmagan xatolik: ${e.message}');
  }

  void dispose() => _dio.close(force: true);
}