import 'package:flutter/material.dart';
import 'package:stacked_services/stacked_services.dart';

import 'app/app.locator.dart';
import 'app/app.router.dart';
import 'app/app.dart';
import 'core/theme/app_theme.dart';
import 'core/services/deep_link_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  await setupDependencies();
  
  // Initialize deep linking
  final deepLinkService = locator<DeepLinkService>();
  await deepLinkService.initialize();
  
  runApp(const MovieBaseApp());
}

class MovieBaseApp extends StatelessWidget {
  const MovieBaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MovieBase',
      theme: AppTheme.darkTheme,
      navigatorKey: StackedService.navigatorKey,
      onGenerateRoute: StackedRouter().onGenerateRoute,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        // Process pending deep link after app is settled with delay
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Future.delayed(const Duration(milliseconds: 2000), () {
            locator<DeepLinkService>().processPendingLink();
          });
        });
        return child!;
      },
    );
  }
}
