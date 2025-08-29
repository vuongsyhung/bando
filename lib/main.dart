import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/api_client.dart';
import 'screens/tabs/account_tab.dart';
import 'screens/tabs/location_tab.dart';
import 'screens/tabs/ride_requests_tab.dart';
import 'screens/tabs/map_tab.dart'; 
import 'screens/login_screen.dart';
import 'package:easy_localization/easy_localization.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('vi'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('vi'),
      startLocale: const Locale('vi'),
      child: const TaxiApp(),
    ),
  );
}

class AuthState extends ChangeNotifier {
  final ApiClient api = ApiClient();
  String? accessToken;
  String? refreshToken;

  bool get isLoggedIn => (accessToken ?? '').isNotEmpty;

  Future<void> setTokens(String access, String refresh) async {
    accessToken = access;
    refreshToken = refresh;
    await api.saveTokens(access, refresh);
    notifyListeners();
  }

  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
    await api.clearTokens();
    notifyListeners();
  }
}

class TaxiApp extends StatelessWidget {
  const TaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthState(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: tr('app.title'),
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
        // 🔤 i18n hooks
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,

        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    if (!auth.isLoggedIn) return const LoginScreen();
    return const HomeShell();
  }
}

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('app.title')),
          actions: const [LanguageSwitcher()],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: tr('tabs.rideRequests')),
              Tab(text: tr('tabs.locations')),
              Tab(text: tr('tabs.map')),
              Tab(text: tr('tabs.account')),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            RideRequestsTab(),
            LocationTab(),
            MapTab(),
            AccountTab(),
          ],
        ),
      ),
    );
  }
}

/// Nút đổi ngôn ngữ trên AppBar
class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.locale.languageCode;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      initialValue: current,
      onSelected: (v) {
        if (v == 'vi') context.setLocale(const Locale('vi'));
        if (v == 'en') context.setLocale(const Locale('en'));
      },
      itemBuilder: (ctx) => const [
        PopupMenuItem(value: 'vi', child: Text('Tiếng Việt')),
        PopupMenuItem(value: 'en', child: Text('English')),
      ],
    );
  }
}
