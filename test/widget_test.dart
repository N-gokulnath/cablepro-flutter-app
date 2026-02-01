// Basic widget test for CablePro
//
// To run tests: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cablepro/app.dart';

void main() {
  testWidgets('CablePro app starts and shows login screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: CableProApp(),
      ),
    );

    // Wait for any async operations
    await tester.pumpAndSettle();

    // Verify the login screen is shown (since not logged in)
    expect(find.text('CablePro'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
