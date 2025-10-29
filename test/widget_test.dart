import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_utssujud_1/pages/login_page.dart';

void main() {
  testWidgets('LoginPage loads correctly', (WidgetTester tester) async {
    // Memuat widget LoginPage
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginPage(),
      ),
    );

    // Pastikan teks utama muncul
    expect(find.text('SUJUD TIME'), findsOneWidget);

    // Pastikan field email dan password muncul
    expect(find.byType(TextField), findsNWidgets(2));

    // Pastikan tombol login muncul
    expect(find.text('login'), findsOneWidget);
  });
}
