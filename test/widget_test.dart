import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:taxi_client/main.dart';

void main() {
  // Cần cho widget test
  TestWidgetsFlutterBinding.ensureInitialized();

  // Mock storage để không lỗi MethodChannel trong test
  FlutterSecureStorage.setMockInitialValues({});

  testWidgets('Hiển thị Login khi chưa đăng nhập', (WidgetTester tester) async {
    await tester.pumpWidget(const TaxiApp());

    // AppBar "Login" + nút "Login" đều có chữ "Login"
    expect(find.text('Login'), findsWidgets);

    // Tồn tại các field cơ bản
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.widgetWithText(TextFormField, 'Email (or phone)'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);

    // Có nút Login
    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
  });
}
