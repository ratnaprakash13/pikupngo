import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class AuthService {
  static String? token;
  static Map<String, dynamic>? currentUser;

  static bool get isLoggedIn {
    if (token == null || token!.isEmpty) return false;
    if (isTokenExpired(token!)) {
      logout();
      return false;
    }
    return true;
  }

  static bool isTokenExpired(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return false;
      final normalized = base64Url.normalize(parts[1]);
      final payloadMap = json.decode(utf8.decode(base64Url.decode(normalized))) as Map<String, dynamic>;
      final exp = payloadMap['exp'];
      if (exp is int) {
        final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
        return DateTime.now().isAfter(expiry);
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> loadSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      final userStr = prefs.getString('current_user');
      if (userStr != null) {
        currentUser = json.decode(userStr) as Map<String, dynamic>?;
      }
    } catch (e) {
      print('Error loading auth session: $e');
    }
  }

  static Future<bool> login(String email, String password) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/auth/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        token = data['token'] as String?;
        currentUser = data['user'] as Map<String, dynamic>?;

        try {
          final prefs = await SharedPreferences.getInstance();
          if (token != null) {
            await prefs.setString('auth_token', token!);
          }
          if (currentUser != null) {
            await prefs.setString('current_user', json.encode(currentUser));
          }
          await prefs.setString('saved_email', email);
          await prefs.setString('saved_password', password);
        } catch (e) {
          print('Error saving auth session: $e');
        }

        return true;
      }
    } catch (e) {
      print('Login API error: $e');
    }
    return false;
  }

  static Future<String?> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    required bool isShipper,
    required bool isDriver,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/auth/register');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'firstName': firstName,
          'lastName': lastName,
          'phone': phone,
          'isShipper': isShipper,
          'isDriver': isDriver,
        }),
      );

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        final data = json.decode(response.body);
        return data['message'] as String? ?? 'Registration failed';
      }
    } catch (e) {
      return e.toString();
    }
  }

  static Future<void> logout() async {
    token = null;
    currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('current_user');
    } catch (e) {
      print('Error clearing auth session: $e');
    }
  }

  static Future<String?> requestPasswordReset(String email) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/auth/forgot-password');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        final data = json.decode(response.body);
        return data['message'] as String? ?? 'Failed to request OTP';
      }
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/auth/reset-password');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'otp': otp,
          'code': otp,
          'newPassword': newPassword,
          'password': newPassword,
          'confirmPassword': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        return null; // Success
      } else {
        final data = json.decode(response.body);
        return data['message'] as String? ?? 'Password reset failed';
      }
    } catch (e) {
      return e.toString();
    }
  }

  static Future<Map<String, dynamic>?> fetchProfile(int userId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/users/profile/$userId');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        currentUser = {...?currentUser, ...data};
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('current_user', json.encode(currentUser));
        return currentUser;
      }
    } catch (_) {}
    return currentUser;
  }

  static Future<bool> updateProfile(int userId, Map<String, dynamic> payload) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/api/users/profile/$userId');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: json.encode(payload),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        currentUser = {...?currentUser, ...payload};
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('current_user', json.encode(currentUser));
        return true;
      }
    } catch (_) {}
    return false;
  }
}
