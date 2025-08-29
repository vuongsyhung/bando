import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../main.dart';
import '../../models/ride_models.dart';
import '../../services/ride_service.dart';
import '../ride_requests_map.dart';

class RideRequestsTab extends StatefulWidget {
  const RideRequestsTab({super.key});

  @override
  State<RideRequestsTab> createState() => _RideRequestsTabState();
}

class _RideRequestsTabState extends State<RideRequestsTab> {
  final _phoneCtrl = TextEditingController();
  final _vehicleCtrl = TextEditingController();
  final _minSeatsCtrl = TextEditingController();
  final _maxSeatsCtrl = TextEditingController();

  final int _pageSize = 10;
  int _page = 1;

  List<RideRequestRead> _items = [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _vehicleCtrl.dispose();
    _minSeatsCtrl.dispose();
    _maxSeatsCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({int? page}) async {
    if (page != null) _page = page;
    final auth = context.read<AuthState>();
    final svc = RideService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final minSeats = int.tryParse(_minSeatsCtrl.text);
      final maxSeats = int.tryParse(_maxSeatsCtrl.text);

      final res = await svc.list(
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        vehicleType: _vehicleCtrl.text.trim().isEmpty ? null : _vehicleCtrl.text.trim(),
        minSeats: minSeats,
        maxSeats: maxSeats,
        page: _page,         // phân trang
        pageSize: _pageSize,
      );
      setState(() => _items = res);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createDialog() async {
    final created = await showDialog<RideRequestCreate>(
      context: context,
      builder: (_) => const _EditRideDialog(), // dùng chung dialog cho tạo/sửa
    );
    if (created == null) return;

    final auth = context.read<AuthState>();
    final svc = RideService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await svc.create(created);
      await _load(page: 1); // sau khi tạo quay về trang 1
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('ride.created'))),
        );
      }
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editDialog(RideRequestRead it) async {
    // map từ Read -> Create (cùng trường)
    final init = RideRequestCreate()
      ..customerName = it.customerName
      ..customerPhone = it.customerPhone
      ..pickupLocation = it.pickupLocation
      ..dropoffLocation = it.dropoffLocation
      ..vehicleType = it.vehicleType
      ..seatCount = it.seatCount
      ..requesterName = it.requesterName
      ..requesterPhone = it.requesterPhone
      ..fareAmount = it.fareAmount
      ..payerName = it.payerName
      ..paymentMethod = it.paymentMethod // int → giữ nguyên
      ..payerPhone = it.payerPhone;

    final updated = await showDialog<RideRequestCreate>(
      context: context,
      builder: (_) => _EditRideDialog(initial: init),
    );
    if (updated == null) return;

    final auth = context.read<AuthState>();
    final svc = RideService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await svc.update(it.id, updated);
      await _load(); // giữ nguyên trang hiện tại
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('ride.updated'))),
        );
      }
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deleteItem(RideRequestRead it) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(tr('common.confirm')),
        content: Text(tr('ride.confirmDelete')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('common.cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(tr('common.delete'))),
        ],
      ),
    );
    if (yes != true) return;

    final auth = context.read<AuthState>();
    final svc = RideService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await svc.delete(it.id);
      // nếu trang hiện tại chỉ còn 1 item và page > 1 => lùi trang
      if (_items.length == 1 && _page > 1) {
        await _load(page: _page - 1);
      } else {
        await _load(page: _page);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('ride.deleted'))),
        );
      }
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canGoPrev = _page > 1;
    final canGoNext = _items.length == _pageSize; // đủ pageSize thì có khả năng còn trang sau

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // Bộ lọc
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _phoneCtrl,
                  decoration: InputDecoration(labelText: tr('ride.filters.phone')),
                ),
              ),
              SizedBox(
                width: 220,
                child: TextField(
                  controller: _vehicleCtrl,
                  decoration: InputDecoration(labelText: tr('ride.filters.vehicleContains')),
                ),
              ),
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _minSeatsCtrl,
                  decoration: InputDecoration(labelText: tr('ride.filters.minSeats')),
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _maxSeatsCtrl,
                  decoration: InputDecoration(labelText: tr('ride.filters.maxSeats')),
                  keyboardType: TextInputType.number,
                ),
              ),
              FilledButton(
                onPressed: _loading ? null : () => _load(page: 1), // tìm kiếm → về trang 1
                child: Text(tr('common.search')),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Hàng action (Tạo + Bản đồ + Phân trang)
          Row(
            children: [
              FilledButton.icon(
                onPressed: _loading ? null : _createDialog,
                icon: const Icon(Icons.add),
                label: Text(tr('ride.newRequest')),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _items.isEmpty
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RideRequestsMapPage(
                              rides: List.of(_items), // danh sách đang hiển thị
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.map),
                label: const Text('Bản đồ điểm đón'),
              ),
              const Spacer(),
              IconButton(
                onPressed: (!_loading && canGoPrev) ? () => _load(page: _page - 1) : null,
                icon: const Icon(Icons.chevron_left),
                tooltip: tr('pagination.prev'),
              ),
              Text('${tr('pagination.page')} $_page'),
              IconButton(
                onPressed: (!_loading && canGoNext) ? () => _load(page: _page + 1) : null,
                icon: const Icon(Icons.chevron_right),
                tooltip: tr('pagination.next'),
              ),
            ],
          ),

          const SizedBox(height: 8),
          if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),

          // Danh sách
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (_, i) {
                      final it = _items[i];
                      return ListTile(
                        title: Text('${it.customerName} – ${it.vehicleType} (${it.seatCount})'),
                        subtitle: Text(
                          '${it.pickupLocation} → ${it.dropoffLocation}\n'
                          '${tr('ride.fare')}: ${it.fareAmount}',
                        ),
                        isThreeLine: true,
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            IconButton(
                              onPressed: () => _editDialog(it),
                              icon: const Icon(Icons.edit),
                              tooltip: tr('common.edit'),
                            ),
                            IconButton(
                              onPressed: () => _deleteItem(it),
                              icon: const Icon(Icons.delete_outline),
                              tooltip: tr('common.delete'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EditRideDialog extends StatefulWidget {
  final RideRequestCreate? initial;
  const _EditRideDialog({this.initial});

  @override
  State<_EditRideDialog> createState() => _EditRideDialogState();
}

class _EditRideDialogState extends State<_EditRideDialog> {
  final RideRequestCreate model = RideRequestCreate();

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      model.customerName = widget.initial!.customerName;
      model.customerPhone = widget.initial!.customerPhone;
      model.pickupLocation = widget.initial!.pickupLocation;
      model.dropoffLocation = widget.initial!.dropoffLocation;
      model.vehicleType = widget.initial!.vehicleType;
      model.seatCount = widget.initial!.seatCount;
      model.requesterName = widget.initial!.requesterName;
      model.requesterPhone = widget.initial!.requesterPhone;
      model.fareAmount = widget.initial!.fareAmount;
      model.payerName = widget.initial!.payerName;
      model.paymentMethod = widget.initial!.paymentMethod; // int
      model.payerPhone = widget.initial!.payerPhone;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    return AlertDialog(
      title: Text(isEdit ? tr('common.edit') : tr('ride.newRequest')),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.customerName')),
                controller: TextEditingController(text: model.customerName),
                onChanged: (v) => model.customerName = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.customerPhone')),
                controller: TextEditingController(text: model.customerPhone),
                onChanged: (v) => model.customerPhone = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.pickup')),
                controller: TextEditingController(text: model.pickupLocation),
                onChanged: (v) => model.pickupLocation = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.dropoff')),
                controller: TextEditingController(text: model.dropoffLocation),
                onChanged: (v) => model.dropoffLocation = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.vehicleType')),
                controller: TextEditingController(text: model.vehicleType),
                onChanged: (v) => model.vehicleType = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.seatCount')),
                keyboardType: TextInputType.number,
                controller: TextEditingController(
                  text: model.seatCount == 0 ? '' : model.seatCount.toString(),
                ),
                onChanged: (v) => model.seatCount = int.tryParse(v) ?? model.seatCount,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.requesterName')),
                controller: TextEditingController(text: model.requesterName),
                onChanged: (v) => model.requesterName = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.requesterPhone')),
                controller: TextEditingController(text: model.requesterPhone),
                onChanged: (v) => model.requesterPhone = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.fareAmount')),
                keyboardType: TextInputType.number,
                controller: TextEditingController(
                  text: model.fareAmount == 0 ? '' : model.fareAmount.toString(),
                ),
                onChanged: (v) => model.fareAmount = num.tryParse(v) ?? model.fareAmount,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.payerName')),
                controller: TextEditingController(text: model.payerName),
                onChanged: (v) => model.payerName = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.paymentMethodInt')),
                keyboardType: TextInputType.number,
                controller: TextEditingController(text: model.paymentMethod.toString()),
                onChanged: (v) => model.paymentMethod = int.tryParse(v) ?? model.paymentMethod,
              ),
              TextField(
                decoration: InputDecoration(labelText: tr('ride.form.payerPhone')),
                controller: TextEditingController(text: model.payerPhone),
                onChanged: (v) => model.payerPhone = v,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr('common.cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, model),
          child: Text(isEdit ? tr('common.save') : tr('common.create')),
        ),
      ],
    );
  }
}
