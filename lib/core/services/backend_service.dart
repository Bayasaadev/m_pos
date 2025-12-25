import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class BackendService {
  late final Dio _dio;

  BackendService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: dotenv.get('BASE_URL'),
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
  }

  Future<Map<String, dynamic>> fetchTerminalInfo(String serialNo) async {
    try {
      final response = await _dio.get('/terminals/$serialNo');
      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(response.data);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      String message = 'Холболтын алдаа';
      if (e.response != null) {
        message = 'Серверийн алдаа: ${e.response?.statusCode}';
      }
      throw Exception(message);
    } catch (e) {
      throw Exception('Алдаа гарлаа: $e');
    }
  }
}

