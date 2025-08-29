import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart' as ll;

class GeocodeService {
  final Dio _http;

  GeocodeService([Dio? dio])
      : _http = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://nominatim.openstreetmap.org',
              headers: {
                
                'User-Agent': 'taxi_client/1.0 (vuongsyhungvsd@gmail.com)',
              },
            ));

  static final _latLngRe =
      RegExp(r'^\s*([+-]?\d+(?:\.\d+)?)\s*,\s*([+-]?\d+(?:\.\d+)?)\s*$');

  /// Trả về LatLng từ chuỗi. Ưu tiên parse "lat,lng". Nếu không thì geocode.
  Future<ll.LatLng?> toLatLng(String input) async {
    // 1) Parse "10.772,106.698"
    final m = _latLngRe.firstMatch(input);
    if (m != null) {
      final lat = double.tryParse(m.group(1)!);
      final lng = double.tryParse(m.group(2)!);
      if (lat != null && lng != null) return ll.LatLng(lat, lng);
    }

    // 2) Geocode địa chỉ chữ qua Nominatim
    final q = input.trim();
    if (q.isEmpty) return null;
    try {
      final res = await _http.get('/search', queryParameters: {
        'q': q,
        'format': 'json',
        'limit': 1,
      });
      if (res.data is List && res.data.isNotEmpty) {
        final item = res.data[0];
        final lat = double.tryParse(item['lat'].toString());
        final lon = double.tryParse(item['lon'].toString());
        if (lat != null && lon != null) {
          return ll.LatLng(lat, lon);
        }
      }
    } catch (_) {
      // nuốt lỗi, trả null để UI vẫn tiếp tục
    }
    return null;
  }
}
