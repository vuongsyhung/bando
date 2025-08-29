import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:easy_localization/easy_localization.dart'; // 👈 i18n

// OpenStreetMap
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as ll;

import '../../main.dart';
import '../../models/loc_models.dart';
import '../../services/loc_service.dart';

class MapTab extends StatefulWidget {
  const MapTab({super.key});

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  // inputs
  final _deviceCtrl = TextEditingController(text: 'driver-001');
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();

  // OSM state
  final fm.MapController _mapCtl = fm.MapController();
  static final ll.LatLng _fallback = ll.LatLng(10.772, 106.698);
  final List<ll.LatLng> _path = [];
  List<fm.Polyline> _polylines = [];
  List<fm.Marker> _markers = [];

  // tracking
  bool _tracking = false;
  StreamSubscription<Position>? _sub;

  // ui
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _lastCurrent;

  @override
  void dispose() {
    _sub?.cancel();
    _deviceCtrl.dispose();
    _fromCtrl.dispose();
    _toCtrl.dispose();
    super.dispose();
  }

  Future<bool> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      setState(() => _error = tr('map.enableLocation'));
      return false;
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
      setState(() => _error = tr('map.permissionRequired'));
      return false;
    }
    return true;
  }

  Future<void> _pushPoint(double lat, double lng) async {
    final point = ll.LatLng(lat, lng);
    _path.add(point);

    _markers = [
      fm.Marker(
        width: 40,
        height: 40,
        point: point,
        child: const Icon(Icons.directions_car, size: 34),
      ),
    ];
    _polylines = [
      fm.Polyline(points: List.of(_path), strokeWidth: 4, color: Colors.blue),
    ];

    // move camera
    _mapCtl.move(point, 16);
    setState(() {});
  }

  Future<void> _startTracking() async {
    if (_tracking) return;
    if (!await _ensurePermission()) return;

    final auth = context.read<AuthState>();
    final svc = LocService(auth.api);

    await _sub?.cancel();
    const settings = LocationSettings(accuracy: LocationAccuracy.best, distanceFilter: 15);

    _sub = Geolocator.getPositionStream(locationSettings: settings).listen(
      (pos) async {
        try {
          final req = LocIngest(
            deviceKey: _deviceCtrl.text.trim().isEmpty ? 'driver-001' : _deviceCtrl.text.trim(),
            lat: pos.latitude,
            lng: pos.longitude,
            accuracy: pos.accuracy,
            ts: DateTime.now().toUtc(),
          );
          await svc.ingest(req); // gửi lên server
          _lastCurrent = {
            'lat': req.lat,
            'lng': req.lng,
            'accuracy': req.accuracy,
            'tsUtc': req.ts.toIso8601String(),
          };
          await _pushPoint(pos.latitude, pos.longitude);
        } catch (e) {
          setState(() => _error = '${tr('map.ingestError')}: $e');
        }
      },
      onError: (e) => setState(() => _error = '${tr('map.gpsStreamError')}: $e'),
    );

    setState(() => _tracking = true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('map.trackingOn'))));
    }
  }

  Future<void> _stopTracking() async {
    await _sub?.cancel();
    _sub = null;
    setState(() => _tracking = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('map.trackingOff'))));
    }
  }

  Future<void> _loadHistory() async {
    final auth = context.read<AuthState>();
    final svc = LocService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
      _path.clear();
      _polylines = [];
      _markers = [];
    });
    try {
      DateTime? from, to;
      if (_fromCtrl.text.isNotEmpty) from = DateTime.parse(_fromCtrl.text);
      if (_toCtrl.text.isNotEmpty) to = DateTime.parse(_toCtrl.text);
      final list = await svc.history(_deviceCtrl.text.trim(), from: from, to: to);
      for (final p in list) {
        await _pushPoint(p.lat, p.lng);
      }
      if (_path.isNotEmpty) _mapCtl.move(_path.last, 14);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd HH:mm:ss', context.locale.toLanguageTag());
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 210,
                child: TextField(
                  controller: _deviceCtrl,
                  decoration: InputDecoration(labelText: tr('map.deviceKey')),
                ),
              ),
              _tracking
                  ? FilledButton.tonalIcon(
                      onPressed: _stopTracking,
                      icon: const Icon(Icons.stop),
                      label: Text(tr('map.stop')),
                    )
                  : FilledButton.tonalIcon(
                      onPressed: _startTracking,
                      icon: const Icon(Icons.play_arrow),
                      label: Text(tr('map.start')),
                    ),
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _fromCtrl,
                  decoration: InputDecoration(labelText: tr('map.from')),
                ),
              ),
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _toCtrl,
                  decoration: InputDecoration(labelText: tr('map.to')),
                ),
              ),
              FilledButton(
                onPressed: _loading ? null : _loadHistory,
                child: Text(tr('map.loadHistory')),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // OSM map
          Expanded(
            child: fm.FlutterMap(
              mapController: _mapCtl,
              options: fm.MapOptions(
                initialCenter: _path.isNotEmpty ? _path.last : _fallback,
                initialZoom: 14,
              ),
              children: [
                fm.TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'taxi_client',
                ),
                fm.PolylineLayer(polylines: _polylines),
                fm.MarkerLayer(markers: _markers),

                // Attribution
                fm.RichAttributionWidget(
                  attributions: const [
                    fm.TextSourceAttribution('© OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (_lastCurrent != null)
            Text(tr(
              'map.currentFmt',
              args: [
                (_lastCurrent!['lat'] as num).toStringAsFixed(6),
                (_lastCurrent!['lng'] as num).toStringAsFixed(6),
                df.format(DateTime.parse(_lastCurrent!['tsUtc']).toLocal()),
              ],
            )),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
        ],
      ),
    );
  }
}
