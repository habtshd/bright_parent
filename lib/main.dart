import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/config/api_config.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_state.dart';
import 'services/notification_service.dart';
import 'views/welcome/parent_slideshow_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConfig.loadPersistedBaseUrl();
  await NotificationService().initialize();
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
            navigatorKey: rootNavigatorKey,
            title: 'Brightside Parent Companion',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appState.themeMode,
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              // Ensure standard mobile status bar (top) and navigation bar (bottom) clearance
              final topPadding = math.max(mediaQuery.padding.top, 36.0);
              final bottomPadding = math.max(mediaQuery.padding.bottom, 22.0);

              return MediaQuery(
                data: mediaQuery.copyWith(
                  padding: mediaQuery.padding.copyWith(
                    top: topPadding,
                    bottom: bottomPadding,
                  ),
                  viewPadding: mediaQuery.viewPadding.copyWith(
                    top: topPadding,
                    bottom: bottomPadding,
                  ),
                ),
                child: child!,
              );
            },
            home: const ParentSlideshowView(),
          );
        },
      ),
    );
  }
}
