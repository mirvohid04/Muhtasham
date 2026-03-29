import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../super_admin/services_s/token_service.dart';
import '../models/banner_model.dart';

class BannerService {
  late final Dio _dio;

  static const String baseUrl =
      'https://wai-nonappropriable-hamza.ngrok-free.dev';

  BannerService() {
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
          debugPrint('[REQUEST] ${options.method} ${options.path}');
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

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        logPrint: (o) => debugPrint('[DIO] $o'),
      ));
    }
  }

  String _fixImageUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    if (raw.startsWith(baseUrl)) return raw;
    if (raw.contains('127.0.0.1:9000')) {
      final uri = Uri.tryParse(raw);
      if (uri != null) {
        final path = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
        return _buildDisplayUrl(path);
      }
    }
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      final uri = Uri.tryParse(raw);
      if (uri != null) {
        final pathParam = uri.queryParameters['path'];
        if (pathParam != null) return _buildDisplayUrl(pathParam);
        final path = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
        if (path.startsWith('api/v1/files/display')) return raw;
        return _buildDisplayUrl(path);
      }
      return raw;
    }
    final decoded = Uri.decodeComponent(raw);
    if (decoded.startsWith('http://') || decoded.startsWith('https://')) return decoded;
    return _buildDisplayUrl(decoded);
  }

  Future<Uint8List?> loadImage(String imageUrl) async {
    try {
      final token = await TokenService.getAccessToken();
      final response = await _dio.get(
        imageUrl,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {
            'ngrok-skip-browser-warning': 'true',
            if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
          },
        ),
      );
      if (response.statusCode == 200) return Uint8List.fromList(response.data);
      return null;
    } catch (e) {
      debugPrint('[IMAGE LOAD ERROR] $e');
      return null;
    }
  }

  String _buildDisplayUrl(String path) {
    final encoded = Uri.encodeComponent(path);
    return '$baseUrl/api/v1/files/display?path=$encoded';
  }

  MultipartFile _dataField(BannerModel banner) {
    final jsonMap = banner.toJson();
    debugPrint('🔍 toJson(): $jsonMap');
    final jsonString = jsonEncode(jsonMap);
    debugPrint('🔍 JSON: $jsonString');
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
          filename: imageName ?? 'banner_${DateTime.now().millisecondsSinceEpoch}.jpg',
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

  void _checkStatus(Response response, String context) {
    final status = response.statusCode ?? 0;
    if (status >= 400) {
      String message = 'Server xatosi';
      try {
        final data = response.data;
        if (data is Map) {
          message = data['message'] ?? data['error'] ?? 'Server xatosi $status';
        } else if (data is String) {
          message = data;
        }
      } catch (e) {
        message = 'Server xatosi $status';
      }
      debugPrint('[ERROR] $context — $message');
      if (status == 401) throw Exception('Avtorizatsiya xatosi');
      if (status == 403) throw Exception('Ruxsat yo\'q');
      if (status == 404) throw Exception('Topilmadi');
      throw Exception(message);
    }
  }

  BannerModel _parseBanner(dynamic responseData) {
    Map<String, dynamic> bannerData;
    if (responseData is Map) {
      if (responseData.containsKey('data') && responseData['data'] is Map) {
        bannerData = Map<String, dynamic>.from(responseData['data']);
      } else if (responseData.containsKey('success') &&
          responseData['success'] == true &&
          responseData.containsKey('data')) {
        bannerData = Map<String, dynamic>.from(responseData['data']);
      } else {
        bannerData = Map<String, dynamic>.from(responseData);
      }
    } else {
      throw Exception('Noto\'g\'ri javob formati');
    }
    final b = BannerModel.fromJson(bannerData);
    return BannerModel(
      id: b.id,
      title: b.title,
      imageUrl: _fixImageUrl(b.imageUrl),
      sortOrder: b.sortOrder,
      expiresAt: b.expiresAt,
      isActive: b.isActive,
    );
  }

  Future<BannerModel> createBanner({
    required BannerModel banner,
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
      if (fileField == null) throw Exception('Rasm yuklanishi shart');
      final formData = FormData.fromMap({
        'data': _dataField(banner),
        'file': fileField,
      });
      debugPrint('[CREATE] So\'rov yuborilmoqda...');
      final response = await _dio.post('/api/banners', data: formData);
      debugPrint('[CREATE] Status: ${response.statusCode}');
      _checkStatus(response, 'createBanner');
      if (response.statusCode == 201 || response.statusCode == 200) {
        return _parseBanner(response.data);
      }
      throw Exception('Yaratishda xatolik: ${response.statusCode}');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<BannerModel>> getAllBanners() async {
    try {
      debugPrint('[GET ALL] So\'rov yuborilmoqda...');
      final response = await _dio.get('/api/banners/all');
      debugPrint('[GET ALL] Status: ${response.statusCode}');
      _checkStatus(response, 'getAllBanners');
      if (response.statusCode == 204) return [];
      if (response.statusCode == 200) {
        final raw = response.data;
        if (raw == null) return [];
        List list = [];
        if (raw is Map) {
          if (raw['success'] == false) throw Exception(raw['message'] ?? 'Server xatosi');
          if (raw.containsKey('data')) {
            final data = raw['data'];
            if (data is List) list = data;
            else if (data != null) list = [data];
          } else if (raw.containsKey('banners') && raw['banners'] is List) {
            list = raw['banners'];
          } else {
            list = raw.values.whereType<Map>().toList();
          }
        } else if (raw is List) {
          list = raw;
        }
        return list.whereType<Map>().map((e) {
          try {
            final b = BannerModel.fromJson(Map<String, dynamic>.from(e));
            return BannerModel(
              id: b.id,
              title: b.title,
              imageUrl: _fixImageUrl(b.imageUrl),
              sortOrder: b.sortOrder,
              expiresAt: b.expiresAt,
              isActive: b.isActive,
            );
          } catch (e) {
            debugPrint('[PARSE ERROR] $e');
            return null;
          }
        }).whereType<BannerModel>().toList();
      }
      throw Exception('Server xatosi: ${response.statusCode}');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<BannerModel> getBannerById(String id) async {
    try {
      final response = await _dio.get('/api/banners/$id');
      _checkStatus(response, 'getBannerById');
      if (response.statusCode == 200) return _parseBanner(response.data);
      throw Exception('Banner topilmadi: ${response.statusCode}');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<BannerModel> updateBanner({
    required String id,
    required BannerModel banner,
    File? image,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    try {
      final map = <String, dynamic>{'data': _dataField(banner)};
      final fileField = await _fileField(
        image: image,
        imageBytes: imageBytes,
        imageName: imageName,
      );
      if (fileField != null) map['file'] = fileField;
      final formData = FormData.fromMap(map);
      final response = await _dio.put('/api/banners/$id', data: formData);
      debugPrint('[UPDATE] Status: ${response.statusCode}');
      _checkStatus(response, 'updateBanner');
      if (response.statusCode == 200) return _parseBanner(response.data);
      throw Exception('Yangilashda xatolik: ${response.statusCode}');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteBanner(String id) async {
    try {
      final response = await _dio.delete('/api/banners/$id');
      _checkStatus(response, 'deleteBanner');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('O\'chirishda xatolik: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<BannerModel> toggleBannerStatus(String id, bool isActive) async {
    try {
      final response = await _dio.patch('/api/banners/$id/status', data: {
        'isActive': isActive,
      });
      _checkStatus(response, 'toggleBannerStatus');
      if (response.statusCode == 200) return _parseBanner(response.data);
      throw Exception('Holatni o\'zgartirishda xatolik: ${response.statusCode}');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      String message = 'Serverda xatolik yuz berdi';
      try {
        if (data is Map) {
          message = data['message'] ?? data['error'] ?? message;
        } else if (data is String) {
          message = data;
        }
      } catch (_) {}
      return Exception('$message (${e.response?.statusCode})');
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Aloqa vaqti tugadi');
      case DioExceptionType.receiveTimeout:
        return Exception('Javob olish vaqti tugadi');
      case DioExceptionType.sendTimeout:
        return Exception('Yuborish vaqti tugadi');
      case DioExceptionType.connectionError:
        return Exception('Internet bilan aloqa yo\'q');
      case DioExceptionType.cancel:
        return Exception('So\'rov bekor qilindi');
      default:
        return Exception('Kutilmagan xatolik: ${e.message}');
    }
  }

  void dispose() {
    _dio.close(force: true);
  }
}