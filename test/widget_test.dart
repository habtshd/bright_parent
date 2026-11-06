import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bright_parent/main.dart';
import 'package:bright_parent/providers/app_state.dart';
import 'package:bright_parent/views/main_shell.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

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

    // Verify exact bottom navigation bar items exist
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Schedule'), findsWidgets);
    expect(find.text('Session Notes'), findsOneWidget);
    expect(find.text('Messages'), findsWidgets);
    expect(find.text('More'), findsOneWidget);
  });
}
