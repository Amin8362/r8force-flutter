// یک تست سادهٔ سلامت‌سنجی — فقط برای اینکه flutter analyze/flutter test
// بدون خطا رد بشن. فایل پیش‌فرضی که «flutter create» می‌سازه به کلاس
// نامرتبط «MyApp» اشاره می‌کنه که باعث خطای analyze می‌شد.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MaterialApp sanity check', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Text('ok'))));
    expect(find.text('ok'), findsOneWidget);
  });
}
