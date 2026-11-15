import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gas_guard/main.dart'; // تأكد أن اسم الحزمة يطابق اسم مشروعك

void main() {
  testWidgets('GasGuard app smoke test', (WidgetTester tester) async {
    // بناء التطبيق وإطلاق إطار العمل
    await tester.pumpWidget(const GasGuardApp());

    // التحقق من أن التطبيق يعمل ويحتوي على عنصر التطبيق الأساسي (MaterialApp)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}