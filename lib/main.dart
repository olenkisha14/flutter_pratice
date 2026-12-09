import 'package:flutter/material.dart';
import 'package:recipe_app/app/app_routes.dart';
import 'package:recipe_app/core/di/dependency_injection.dart';
import 'package:recipe_app/core/session_storage.dart';
import 'package:recipe_app/core/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  getIt<SessionStorage>().onExpired = AppRoutes.onSessionExpired;
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final materialTheme = MaterialTheme(Theme.of(context).textTheme);

    return MaterialApp(
      title: 'Recetas',
      debugShowCheckedModeBanner: false,
      theme: materialTheme.light(),
      darkTheme: materialTheme.dark(),
      highContrastTheme: materialTheme.lightHighContrast(),
      highContrastDarkTheme: materialTheme.darkHighContrast(),
      navigatorKey: AppRoutes.navigatorKey,
      scaffoldMessengerKey: AppRoutes.scaffoldMessengerKey,
      home: AppRoutes.onboarding(),
    );
  }
}