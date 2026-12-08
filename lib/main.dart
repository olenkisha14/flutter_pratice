import 'package:flutter/material.dart';
import 'package:flutter_practice/app/app_routes.dart';
import 'package:flutter_practice/core/di/dependency_injection.dart';
import 'package:flutter_practice/core/session_storage.dart';
import 'package:flutter_practice/core/theme.dart';

Future<void> main() async {
  // Inicializa el binding de Flutter requerido por plugins nativos (sqflite, shared_preferences).
  WidgetsFlutterBinding.ensureInitialized();
  // Registra dependencias y recupera la sesión almacenada antes de renderizar la UI.
  await setupDependencies();
  // Si alguna petición protegida devuelve 401, redirige al login globalmente.
  getIt<SessionStorage>().onExpired = AppRoutes.onSessionExpired;
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Paleta exportada de Material Theme Builder (lib/core/theme.dart).
    final materialTheme = MaterialTheme(Theme.of(context).textTheme);

    return MaterialApp(
      // ⚠️ CAMBIA: nombre visible de la aplicación en el sistema.
      title: 'Mi Catálogo',
      debugShowCheckedModeBanner: false,
      theme: materialTheme.light(),
      darkTheme: materialTheme.dark(),
      // Se usan cuando el sistema tiene activado "alto contraste".
      highContrastTheme: materialTheme.lightHighContrast(),
      highContrastDarkTheme: materialTheme.darkHighContrast(),
      navigatorKey: AppRoutes.navigatorKey,
      scaffoldMessengerKey: AppRoutes.scaffoldMessengerKey,
      // ⚠️ CAMBIA: pantalla inicial.
      // 🔌 ONBOARDING: sin onboarding → `home: AppRoutes.startPage()`.
      // Las rutas centralizadas viven en lib/app/app_routes.dart.
      home: AppRoutes.onboarding(),
    );
  }
}
