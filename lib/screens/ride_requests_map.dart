import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as ll;

import '../models/ride_models.dart'; // nếu file nằm trong tabs: ../../models/ride_models.dart
import '../services/geocode_service.dart';

class RideRequestsMapPage extends StatefulWidget {
  final List<RideRequestRead> rides;   // danh sách hiện có
  const RideRequestsMapPage({super.key, required this.rides});

  @override
  State<RideRequestsMapPage> createState() => _RideRequestsMapPageState();
}

class _RideRequestsMapPageState extends State<RideRequestsMapPage> {
  final fm.MapController _mapCtl = fm.MapController();
  final _geo = GeocodeService();
  final List<fm.Marker> _markers = [];
  bool _loading = true;
  String? _error;

  static final ll.LatLng _fallback = ll.LatLng(10.772, 106.698);

  @override
  void initState() {
    super.initState();
    _loadMarkers();
  }

  Future<void> _loadMarkers() async {
    setState(() { _loading = true; _error = null; _markers.clear(); });

    try {
      // tôn trọng OSM: chỉ geocode một số lượng vừa phải / có delay nhẹ
      final toProcess = widget.rides.take(25); // tránh bắn quá nhiều
      for (final r in toProcess) {
        final pos = await _geo.toLatLng(r.pickupLocation);
        if (pos == null) continue;

        _markers.add(
          fm.Marker(
            point: pos,
            width: 44,
            height: 44,
            child: Tooltip(
              message: '${r.customerName}\n${r.pickupLocation}',
              child: const Icon(Icons.place, size: 36, color: Colors.red),
            ),
          ),
        );

        // delay nhỏ để lịch sự với Nominatim (tuỳ chỉnh)
        await Future.delayed(const Duration(milliseconds: 200));
      }

      if (_markers.isNotEmpty) {
        _mapCtl.move(_markers.first.point, 12); // ✅ bỏ cast
      }
    } catch (e) {
      _error = '$e';
    } finally {
      if (mounted) setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pickup map')),
      body: Stack(
        children: [
          fm.FlutterMap(
            mapController: _mapCtl,
            options: fm.MapOptions(
              initialCenter: _markers.isNotEmpty ? _markers.first.point : _fallback, // ✅ bỏ cast
              initialZoom: 12,
            ),
            children: [
              fm.TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'taxi_client',
              ),
              fm.MarkerLayer(markers: _markers),
              fm.RichAttributionWidget(
                attributions: const [
                  fm.TextSourceAttribution('© OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          if (_loading)
            const Positioned.fill(
              child: IgnorePointer(
                ignoring: true,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          if (_error != null)
            Positioned(
              left: 12, right: 12, bottom: 12,
              child: Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(_error!, style: const TextStyle(color: Colors.red)),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loadMarkers,
        icon: const Icon(Icons.refresh),
        label: const Text('Reload'),
      ),
    );
  }
}
