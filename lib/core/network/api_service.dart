import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio;

  ApiService(this._dio) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // جلب التوكن من التخزين المحلي وإضافته للترويسة تلقائياً
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('jwt_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        // معالجة الأخطاء الشائعة مثل 401 (غير مصرح له)
        if (e.response?.statusCode == 401) {
          // يمكن هنا تنفيذ منطق تسجيل الخروج التلقائي
        }
        return handler.next(e);
      },
    ));
  }

  // دالة موحدة لإرسال طلبات GET
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // دالة موحدة لإرسال طلبات POST
  Future<Response> post(String path, {dynamic data}) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout) {
      return Exception("Connection timeout. Please check your internet.");
    }
    return Exception(e.response?.data['detail'] ?? "Something went wrong");
  }
}
