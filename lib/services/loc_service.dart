import '../core/api_client.dart';
import '../models/loc_models.dart';

class LocService {
  final ApiClient _api;
  LocService(this._api);

  Future<bool> ingest(LocIngest req) async {
    final res = await _api.dio.post('/api/loc/ingest', data: req.toJson());
    return res.statusCode == 200;
  }

  Future<Map<String, dynamic>?> current(String deviceKey) async {
    final res = await _api.dio.get('/api/loc/current', queryParameters: {'deviceKey': deviceKey});
    return res.data as Map<String, dynamic>?;
  }

  Future<List<LocPoint>> history(String deviceKey, {DateTime? from, DateTime? to}) async {
    final q = {
      'deviceKey': deviceKey,
      if (from != null) 'from': from.toUtc().toIso8601String(),
      if (to != null) 'to': to.toUtc().toIso8601String(),
    };
    final res = await _api.dio.get('/api/loc/history', queryParameters: q);
    final list = (res.data['points'] as List).cast<Map<String, dynamic>>();
    return list.map((j) => LocPoint.fromJson(j)).toList();
  }
}
