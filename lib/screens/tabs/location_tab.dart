import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart'; // 👈 thêm
import '../../main.dart';
import '../../models/loc_models.dart';
import '../../services/loc_service.dart';

class LocationTab extends StatefulWidget {
  const LocationTab({super.key});

  @override
  State<LocationTab> createState() => _LocationTabState();
}

class _LocationTabState extends State<LocationTab> {
  final _deviceCtrl = TextEditingController(text: 'driver-001');
  final _latCtrl = TextEditingController(text: '10.772');
  final _lngCtrl = TextEditingController(text: '106.698');
  final _accCtrl = TextEditingController(text: '5');

  final _histFromCtrl = TextEditingController();
  final _histToCtrl = TextEditingController();

  List<LocPoint> _history = [];
  Map<String, dynamic>? _current;
  String? _error;
  bool _loading = false;

  Future<void> _ingest() async {
    final auth = context.read<AuthState>();
    final svc = LocService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final req = LocIngest(
        deviceKey: _deviceCtrl.text.trim(),
        lat: double.parse(_latCtrl.text),
        lng: double.parse(_lngCtrl.text),
        accuracy: double.tryParse(_accCtrl.text),
      );
      final ok = await svc.ingest(req);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ok ? tr('loc.ingestOk') : tr('loc.ingestFailed'))),
        );
      }
    } catch (e) {
      setState(() {
        _error = '$e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _getCurrent() async {
    final auth = context.read<AuthState>();
    final svc = LocService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await svc.current(_deviceCtrl.text.trim());
      setState(() {
        _current = res;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _getHistory() async {
    final auth = context.read<AuthState>();
    final svc = LocService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      DateTime? from, to;
      if (_histFromCtrl.text.isNotEmpty) from = DateTime.parse(_histFromCtrl.text);
      if (_histToCtrl.text.isNotEmpty) to = DateTime.parse(_histToCtrl.text);
      final res = await svc.history(_deviceCtrl.text.trim(), from: from, to: to);
      setState(() {
        _history = res;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd HH:mm:ss', context.locale.toLanguageTag()); // 👈 theo locale
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _deviceCtrl,
                  decoration: InputDecoration(labelText: tr('loc.deviceKey')),
                ),
              ),
              SizedBox(
                width: 140,
                child: TextField(
                  controller: _latCtrl,
                  decoration: InputDecoration(labelText: tr('loc.lat')),
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(
                width: 140,
                child: TextField(
                  controller: _lngCtrl,
                  decoration: InputDecoration(labelText: tr('loc.lng')),
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _accCtrl,
                  decoration: InputDecoration(labelText: tr('loc.accuracyMeters')),
                  keyboardType: TextInputType.number,
                ),
              ),
              FilledButton(
                onPressed: _loading ? null : _ingest,
                child: Text(tr('loc.ingest')),
              ),
              FilledButton(
                onPressed: _loading ? null : _getCurrent,
                child: Text(tr('loc.getCurrent')),
              ),
            ]),
            const SizedBox(height: 16),
            Text('${tr('loc.current')}: ${_current ?? '(${tr('common.none')})'}'),
            const Divider(),
            Wrap(spacing: 8, runSpacing: 8, children: [
              SizedBox(
                width: 230,
                child: TextField(
                  controller: _histFromCtrl,
                  decoration: InputDecoration(labelText: tr('loc.from')),
                ),
              ),
              SizedBox(
                width: 230,
                child: TextField(
                  controller: _histToCtrl,
                  decoration: InputDecoration(labelText: tr('loc.to')),
                ),
              ),
              FilledButton(
                onPressed: _loading ? null : _getHistory,
                child: Text(tr('loc.loadHistory')),
              ),
            ]),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 8),
            SizedBox(
              height: 300,
              child: ListView.separated(
                itemCount: _history.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (_, i) {
                  final p = _history[i];
                  return ListTile(
                    title: Text('${p.lat}, ${p.lng}'),
                    subtitle: Text('t=${df.format(p.tsUtc.toLocal())}  acc=${p.accuracy ?? '-'} m'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
