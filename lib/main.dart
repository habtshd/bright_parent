import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_state.dart';
import 'views/welcome/parent_slideshow_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BrightsideParentApp());
}

class BrightsideParentApp extends StatelessWidget {
  const BrightsideParentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: Consumer<AppState>(
        builder: (context, appState, _) {
          return MaterialApp(
            title: 'Brightside Parent Companion',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appState.themeMode,
            home: const ParentSlideshowView(),
          );
        },
      ),
    );
  }
}
