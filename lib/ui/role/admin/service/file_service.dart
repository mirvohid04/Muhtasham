import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../../super_admin/services_s/token_service.dart';

class FileService {
  static const String baseUrl = 'https://wai-nonappropriable-hamza.ngrok-free.dev';

  static Future<Uint8List?> getImage(String imageUrl) async {
    try {
      final token = await TokenService.getAccessToken();
      if (token == null) {
        throw Exception('Token topilmadi');
      }

      final Uri uri = _buildUri(imageUrl);

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        print('Xatolik: ${response.statusCode} - ${response.reasonPhrase}');
        return null;
      }
    } catch (e) {
      print('Rasm yuklashda xatolik: $e');
      return null;
    }
  }

  static Uri _buildUri(String imageUrl) {
    if (imageUrl.startsWith('http')) {
      final uri = Uri.parse(imageUrl);
      final path = uri.queryParameters['path'];

      if (path != null) {
        return Uri.parse('$baseUrl/api/v1/files/display')
            .replace(queryParameters: {'path': path});
      }
      return uri;
    } else {
      return Uri.parse('$baseUrl/api/v1/files/display')
          .replace(queryParameters: {'path': imageUrl});
    }
  }
}