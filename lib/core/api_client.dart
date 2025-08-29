import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

//const String kBaseUrl = "http://192.168.2.6:5190"; // Android emulator to host machine. 
//const String kBaseUrl = "http://localhost:5190"; // Chạy trên desktop 
const String kBaseUrl = "http://127.0.0.1:5190";

class ApiClient {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  ApiClient._(this._dio, this._storage);

  factory ApiClient() {
    final storage = const FlutterSecureStorage();
    final dio = Dio(BaseOptions(baseUrl: kBaseUrl, connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 20)));
    final client = ApiClient._(dio, storage);

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (opts, handler) async {
        final token = await storage.read(key: 'accessToken');
        if (token != null && token.isNotEmpty) {
          opts.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(opts);
      },
      onError: (e, handler) async {
        // Auto-refresh on 401
        if (e.response?.statusCode == 401) {
          final refreshed = await client._tryRefreshToken();
          if (refreshed) {
            // retry original request
            final req = e.requestOptions;
            final newToken = await storage.read(key: 'accessToken');
            req.headers['Authorization'] = 'Bearer $newToken';
            try {
              final clone = await dio.fetch(req);
              return handler.resolve(clone);
            } catch (e2) {
              return handler.reject(e2 as DioException);
            }
          }
        }
        handler.next(e);
      },
    ));
    return client;
  }

  Dio get dio => _dio;

  Future<bool> _tryRefreshToken() async {
    final refresh = await _storage.read(key: 'refreshToken');
    if (refresh == null || refresh.isEmpty) return false;
    try {
      final res = await _dio.post('/api/auth/refresh', data: {'refreshToken': refresh});
      final data = res.data as Map<String, dynamic>;
      final newAccess = data['accessToken'] as String?;
      final newRefresh = data['refreshToken'] as String?;
      if (newAccess != null) await _storage.write(key: 'accessToken', value: newAccess);
      if (newRefresh != null) await _storage.write(key: 'refreshToken', value: newRefresh);
      return newAccess != null;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveTokens(String access, String refresh) async {
    await _storage.write(key: 'accessToken', value: access);
    await _storage.write(key: 'refreshToken', value: refresh);
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: 'accessToken');
    await _storage.delete(key: 'refreshToken');
  }
}
