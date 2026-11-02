import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:bright_parent/main.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/views/main_shell.dart';

void main() {
  testWidgets('Brightside Parent App loads onboarding slideshow smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BrightsideParentApp());

    // Verify slideshow onboarding UI elements render
    expect(find.text('Helping Your Children Grow'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('Brightside Parent App MainShell renders bottom navigation bar for Parent', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const MaterialApp(
          home: MainShell(),
        ),
      ),
    );

    // Verify bottom navigation bar items exist for Parent role
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
  });
}
