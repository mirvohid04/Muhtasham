import 'dart:io';
import 'package:dio/dio.dart';
import 'package:muhtasham_food/ui/role/super_admin/services_s/token_service.dart';
import '../models_s/admin_get_model.dart';

class AdminService {
  late final Dio _dio;

  AdminService() {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://wai-nonappropriable-hamza.ngrok-free.dev',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenService.getAccessToken();
          if (token != null) {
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


  Future<Map<String, dynamic>> createAdmin( model) async {
    try {
      final response = await _dio.post(
        '/api/superadmin/admins',
        data: model,
      );
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getAdmins({
    int page = 0,
    int size = 20,
    String sort = 'name',
  }) async {
    try {
      final response = await _dio.get(
        '/api/superadmin/admins',
        queryParameters: {
          'page': page,
          'size': size,
          'sort': sort,
        },
      );
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getAdmin(String id) async {
    try {
      final response = await _dio.get('/api/superadmin/admins/$id');
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateAdmin(String id, AdminGetModel model) async {
    try {
      final response = await _dio.put(
        '/api/superadmin/admins/$id',
        data: model.toJson(),
      );
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateAdminStatus(String id, String status) async {
    try {
      final response = await _dio.patch(
        '/api/superadmin/admins/$id/status',
        data: {'status': status},
      );
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> deleteAdmin(String id) async {
    try {
      final response = await _dio.delete('/api/superadmin/admins/$id');
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }


  Map<String, dynamic> _handleResponse(Response response) {
    if (response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      return {'success': true, 'data': response.data};
    }
    return {
      'success': false,
      'message': _extractMessage(response.data) ??
          'Xatolik yuz berdi: ${response.statusCode}',
    };
  }

  Map<String, dynamic> _handleError(dynamic e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
          return {'success': false, 'message': 'Ulanish vaqti tugadi'};
        case DioExceptionType.connectionError:
        // ignore: avoid_print
          print('DIO CONNECTION ERROR: ${e.error} | ${e.message}');
          return {'success': false, 'message': 'Ulanishda xatolik: ${e.error}'};
        case DioExceptionType.badResponse:
          final msg = _extractMessage(e.response?.data);
          return {
            'success': false,
            'message': msg ?? 'Server xatoligi: ${e.response?.statusCode}',
          };
        case DioExceptionType.cancel:
          return {'success': false, 'message': 'So\'rov bekor qilindi'};
        default:
          return {'success': false, 'message': 'Xatolik: ${e.message}'};
      }
    }
    if (e is SocketException) {
      return {'success': false, 'message': 'Tarmoq xatoligi: ${e.message}'};
    }
    return {'success': false, 'message': 'Kutilmagan xatolik: $e'};
  }

  String? _extractMessage(dynamic data) {
    if (data is Map && data.containsKey('message')) {
      return data['message']?.toString();
    }
    return null;
  }
}