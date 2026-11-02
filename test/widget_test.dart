import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:bright_parent/main.dart';
import 'package:bright_parent/models/models.dart';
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

  testWidgets('Brightside App switches to Therapist Portal shell with dedicated navigation', (WidgetTester tester) async {
    final appState = AppState();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appState,
        child: const MaterialApp(
          home: MainShell(),
        ),
      ),
    );

    // Switch role to Therapist
    appState.setRole(UserRole.therapist);
    await tester.pumpAndSettle();

    // Verify Therapist bottom navigation bar items render
    expect(find.text('Agenda'), findsOneWidget);
    expect(find.text('Students'), findsOneWidget);
    expect(find.text('Clinical Notes'), findsOneWidget);
    expect(find.text('Care Plans'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
  });
}
