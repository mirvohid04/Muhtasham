import 'dart:io';

import 'package:dio/dio.dart';
import 'package:muhtasham_food/ui/role/super_admin/models_s/courer_add_model.dart';
import 'package:muhtasham_food/ui/role/super_admin/services_s/token_service.dart';

class CourerServise {
  late final Dio _dio;

  CourerServise() {
    _dio = Dio(
      BaseOptions(
        baseUrl: "https://wai-nonappropriable-hamza.ngrok-free.dev",
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        connectTimeout: Duration(seconds: 15),
        receiveTimeout: Duration(seconds: 15),
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenService.getAccessToken();
          if (token != null) {
            options.headers["Authorization"] = "Bearer $token";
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

  Future<Map<String, dynamic>> createCourer(CourerAddModel model) async {
    try {
      final response = await _dio.post(
        '/api/superadmin/couriers',
        data: model.toJson(),
      );
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

// getAll ham yo'q:
  Future<Map<String, dynamic>> getCourers({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await _dio.get(
        '/api/superadmin/couriers',
        queryParameters: {'page': page, 'size': size},
      );
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String,dynamic>> getCourer(String id)async{
    try{final response=await _dio.get("/api/superadmin/couriers/$id");
    return _handleResponse(response);
    }catch(e){
      return _handleError(e);
    }
  }




  Future<Map<String, dynamic>> updateCourer(String id, CourerAddModel model) async {
    try {
      final response = await _dio.put(
        '/api/superadmin/couriers/$id',
        data: model.toJson(),
      );
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateCourerStatus(String id, String status) async {
    try {
      final response = await _dio.patch(
        '/api/superadmin/couriers/$id/status',
        data: {'status': status},
      );
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<Map<String, dynamic>> deleteCourer(String id) async {
    try {
      final response = await _dio.delete('/api/superadmin/couriers/$id');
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
