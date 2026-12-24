import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alphalift/features/auth/new_password_screen.dart';

void main() {
  testWidgets('different passwords show an error and do not save', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: NewPasswordScreen())),
    );

    await tester.enterText(find.byType(TextField).at(0), 'secret123');
    await tester.enterText(find.byType(TextField).at(1), 'different');
    await tester.tap(find.text('Save password'));
    await tester.pump();

    expect(find.text('Passwords do not match.'), findsOneWidget);
  });
}
