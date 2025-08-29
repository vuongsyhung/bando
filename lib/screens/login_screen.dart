import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart'; 
import '../models/auth_models.dart';
import '../services/auth_service.dart';
import '../main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _idCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();
    final authService = AuthService(authState.api);

    return Scaffold(
      appBar: AppBar(title: Text(tr('login.title'))), // 👈 i18n
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _idCtrl,
                      decoration: InputDecoration(labelText: tr('login.emailOrPhone')), // 👈
                      validator: (v) =>
                          (v == null || v.isEmpty) ? tr('validation.required') : null, // 👈
                    ),
                    TextFormField(
                      controller: _pwdCtrl,
                      obscureText: true,
                      decoration: InputDecoration(labelText: tr('login.password')), // 👈
                      validator: (v) =>
                          (v == null || v.isEmpty) ? tr('validation.required') : null, // 👈
                    ),
                    const SizedBox(height: 16),
                    if (_error != null)
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _loading
                          ? null
                          : () async {
                              if (!_formKey.currentState!.validate()) return;
                              setState(() {
                                _loading = true;
                                _error = null;
                              });
                              try {
                                final tokens = await authService.login(
                                  LoginRequest(
                                    identifier: _idCtrl.text.trim(),
                                    password: _pwdCtrl.text,
                                  ),
                                );
                                await authState.setTokens(
                                  tokens.accessToken,
                                  tokens.refreshToken,
                                );
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(tr('login.success'))),
                                );
                              } catch (e) {
                                setState(() {
                                  _error = '${tr('login.failed')}: $e'; // 👈 i18n
                                });
                              } finally {
                                if (mounted) {
                                  setState(() {
                                    _loading = false;
                                  });
                                }
                              }
                            },
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(tr('login.signIn')), // 👈
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
