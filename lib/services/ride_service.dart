import '../core/api_client.dart';
import '../models/ride_models.dart';

class RideService {
  final ApiClient _api;
  RideService(this._api);

  Future<List<RideRequestRead>> list({
    String? phone,
    String? vehicleType,
    int? minSeats,
    int? maxSeats,
    int page = 1,
    int pageSize = 20,
  }) async {
    final q = {
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      if (vehicleType != null && vehicleType.isNotEmpty) 'vehicleType': vehicleType,
      if (minSeats != null) 'minSeats': minSeats.toString(),
      if (maxSeats != null) 'maxSeats': maxSeats.toString(),
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };
    final res = await _api.dio.get('/api/riderequests', queryParameters: q);
    final data = (res.data as List).cast<Map<String, dynamic>>();
    return data.map((j) => RideRequestRead.fromJson(j)).toList();
  }

  Future<RideRequestRead> create(RideRequestCreate req) async {
    final res = await _api.dio.post('/api/riderequests', data: req.toJson());
    return RideRequestRead.fromJson(res.data);
  }

  Future<RideRequestRead> update(String id, RideRequestCreate req) async {
    final res = await _api.dio.put('/api/riderequests/$id', data: req.toJson());
    return RideRequestRead.fromJson(res.data);
  }

  Future<void> delete(String id) async {
    await _api.dio.delete('/api/riderequests/$id');
  }
}
