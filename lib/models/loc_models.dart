class LocIngest {
  final String deviceKey;
  final double lat;
  final double lng;
  final double? accuracy;
  final DateTime ts; // client timestamp

  LocIngest({required this.deviceKey, required this.lat, required this.lng, this.accuracy, DateTime? ts})
      : ts = ts ?? DateTime.now().toUtc();

  Map<String, dynamic> toJson() => {
        'deviceKey': deviceKey,
        'lat': lat,
        'lng': lng,
        'accuracy': accuracy,
        'ts': ts.toUtc().toIso8601String(),
      };
}

class LocPoint {
  final DateTime tsUtc;
  final double lat;
  final double lng;
  final double? accuracy;
  LocPoint({required this.tsUtc, required this.lat, required this.lng, this.accuracy});
  factory LocPoint.fromJson(Map<String, dynamic> j) => LocPoint(
        tsUtc: DateTime.parse(j['tsUtc'] as String),
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        accuracy: j['accuracy'] == null ? null : (j['accuracy'] as num).toDouble(),
      );
}
