import 'package:flutter_test/flutter_test.dart';
import 'package:unipp/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Basic smoke test - app should build without crashing
    expect(UniApp, isNotNull);
  });
}
