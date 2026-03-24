import 'package:dio/dio.dart';
import '../../../core/network/api_service.dart';
import '../../models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final ApiService _apiService;

  AuthService(this._apiService);

  // تسجيل مستخدم جديد
  Future<UserModel> register(String email, String password, String fullName) async {
    final response = await _apiService.post('/auth/register', data: {
      'email': email,
      'password': password,
      'full_name': fullName,
    });
    return UserModel.fromJson(response.data);
  }

  // تسجيل الدخول وجلب التوكن
  Future<String> login(String email, String password) async {
    final formData = FormData.fromMap({
      'username': email,
      'password': password,
    });

    final response = await _apiService.post('/auth/login', data: formData);
    final token = response.data['access_token'];

    // حفظ التوكن محلياً
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
    
    return token;
  }

  // تسجيل الخروج
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  // جلب بيانات المستخدم الحالي (Profile)
  Future<UserModel> getMe() async {
    final response = await _apiService.get('/auth/me');
    return UserModel.fromJson(response.data);
  }
}
