import '../core/api_client.dart';
import '../models/auth_models.dart';

class AuthService {
  final ApiClient _api;
  AuthService(this._api);

  Future<AuthTokens> login(LoginRequest req) async {
    final res = await _api.dio.post('/api/Auth/login', data: req.toJson());
    return AuthTokens.fromJson(res.data);
    // Save tokens outside here (UI/AuthState) to coordinate refresh & logout.
  }

  Future<void> register(RegisterRequest req) async {
    await _api.dio.post('/api/auth/register', data: req.toJson());
  }

  Future<bool> revoke(String refreshToken) async {
    final res = await _api.dio.post('/api/auth/revoke', data: {'refreshToken': refreshToken});
    return res.statusCode == 200;
  }

  Future<MeInfo> me() async {
    final res = await _api.dio.get('/api/auth/me');
    return MeInfo.fromJson(res.data as Map<String, dynamic>);
  }

  Future<bool> changePassword(String current, String newPassword) async {
    final res = await _api.dio.post('/api/auth/change-password', data: {
      'currentPassword': current,
      'newPassword': newPassword,
    });
    return res.statusCode == 200;
  }
}
