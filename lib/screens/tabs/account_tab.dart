import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../main.dart';
import '../../services/auth_service.dart';

class AccountTab extends StatefulWidget {
  const AccountTab({super.key});

  @override
  State<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<AccountTab> {
  String? _me;
  String? _error;
  bool _loading = false;

  final _curCtrl = TextEditingController();
  final _newCtrl = TextEditingController();

  bool _showCur = false;
  bool _showNew = false;

  @override
  void dispose() {
    _curCtrl.dispose();
    _newCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMe() async {
    final auth = context.read<AuthState>();
    final svc = AuthService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final me = await svc.me();
      setState(() {
        _me = 'sub=${me.sub}, email=${me.email}, name=${me.name}';
      });
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _changePwd() async {
    // ✅ kiểm tra đầu vào tối thiểu
    final cur = _curCtrl.text;
    final next = _newCtrl.text;
    if (cur.isEmpty || next.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('account.change.inputRequired'))),
      );
      return;
    }
    if (next.length < 6) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('account.change.minLen'))),
      );
      return;
    }
    if (cur == next) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('account.change.sameAsOld'))),
      );
      return;
    }

    final auth = context.read<AuthState>();
    final svc = AuthService(auth.api);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ok = await svc.changePassword(cur, next);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? tr('account.change.ok') : tr('account.change.fail'))),
      );
      if (ok) {
        _curCtrl.clear();
        _newCtrl.clear();
        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FilledButton(
                onPressed: _loading ? null : _loadMe,
                child: Text(tr('account.me')),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: _loading ? null : () async => auth.clear(),
                child: Text(tr('account.logout')),
              ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 8),
          SelectableText(_me ?? tr('account.noProfile')),
          const Divider(height: 24),

          Text(tr('account.change.title'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),

          TextField(
            controller: _curCtrl,
            obscureText: !_showCur,
            enabled: !_loading,
            decoration: InputDecoration(
              labelText: tr('account.change.currentPwd'),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _showCur = !_showCur),
                icon: Icon(_showCur ? Icons.visibility_off : Icons.visibility),
              ),
            ),
          ),
          TextField(
            controller: _newCtrl,
            obscureText: !_showNew,
            enabled: !_loading,
            decoration: InputDecoration(
              labelText: tr('account.change.newPwd'),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _showNew = !_showNew),
                icon: Icon(_showNew ? Icons.visibility_off : Icons.visibility),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _loading ? null : _changePwd,
            child: Text(tr('account.change.btn')),
          ),
        ],
      ),
    );
  }
}
