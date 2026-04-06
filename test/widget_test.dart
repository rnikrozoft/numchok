// This is a basic Flutter widget test.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numchok_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('app loads and deck strip is present', (WidgetTester tester) async {
    await tester.pumpWidget(const NumchokApp());
    await tester.pumpAndSettle();

    expect(find.text('ปัดนิ้วที่ไพ่แล้วดึงขึ้น'), findsOneWidget);
    expect(find.byKey(const ValueKey('deck-picker')), findsOneWidget);
  });
}
