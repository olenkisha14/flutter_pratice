import 'package:flutter/material.dart';
import 'package:flutter_practice/core/di/dependency_injection.dart';
import 'package:flutter_practice/features/auth/application/logout_use_case.dart';
import 'package:flutter_practice/features/auth/application/restore_session_use_case.dart';
import 'package:flutter_practice/features/auth/presentation/login_page.dart';
import 'package:flutter_practice/features/auth/presentation/login_view_model.dart';
import 'package:flutter_practice/features/main/main_page.dart';
// 🔌 REGISTER
import 'package:flutter_practice/features/auth/presentation/register_page.dart';
import 'package:flutter_practice/features/auth/presentation/register_view_model.dart';
// 🔌 ONBOARDING
import 'package:flutter_practice/features/onboarding/presentation/onboarding_page.dart';

/// Centraliza todas las transiciones de navegación de la aplicación.
///
/// Las features están desacopladas entre sí: cada pantalla expone callbacks
/// (`onLoginSuccess`, `onStart`, `onLogout`, etc.) y este archivo decide el destino.
///
/// Recorrido principal:
///   Onboarding -> SessionGate -> (con sesión: MainPage | sin sesión: LoginPage)
///   LoginPage -> MainPage -> (logout / 401) -> LoginPage
class AppRoutes {
  AppRoutes._();

  /// Llaves globales para navegar y mostrar SnackBars sin depender de un BuildContext local.
  static final navigatorKey = GlobalKey<NavigatorState>();
  static final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  // 🔌 ONBOARDING: ruta inicial de bienvenida. Sin onboarding → borra este
  // método y en main.dart usa `home: AppRoutes.startPage()`.
  static Widget onboarding() =>
      OnboardingPage(onStart: (context) => _clearAndPush(context, startPage()));

  /// Pantalla intermedia que evalúa si existe sesión antes de entrar a Main o Login.
  static Widget startPage() => const SessionGate();

  // Autenticación: Login y Registro.
  static Widget login() => LoginPage(
    viewModel: getIt<LoginViewModel>(),
    onLoginSuccess: (context) => _clearAndPush(context, main()),
    // 🔌 REGISTER: sin registro → borra esta línea (el enlace desaparece solo).
    onRegisterTap: _openRegister,
  );

  // 🔌 REGISTER: abre el formulario de registro y retorna el correo creado
  // (o null si cancela). Sin registro → borra este método.
  static Future<String?> _openRegister(BuildContext context) {
    return Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterPage(viewModel: getIt<RegisterViewModel>()),
      ),
    );
  }

  // Contenedor principal con tabs.
  static Widget main() => MainPage(onLogout: _logout);

  static Future<void> _logout(BuildContext context) async {
    await getIt<LogoutUseCase>().execute();
    if (context.mounted) _clearAndPush(context, login());
  }

  /// Invocado por SessionStorage.expire() cuando un endpoint devuelve 401.
  static void onSessionExpired() {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => login()),
      (_) => false,
    );
    scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(
        content: Text('La sesión ha caducado. Inicia sesión nuevamente.'),
      ),
    );
  }

  // Limpia el historial de navegación para impedir volver atrás con el botón del sistema.
  static void _clearAndPush(BuildContext context, Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => page),
      (_) => false,
    );
  }
}

/// Pantalla puente que muestra un indicador de carga mientras verifica la sesión
/// guardada mediante `RestoreSessionUseCase` y redirige a MainPage o LoginPage.
class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  @override
  void initState() {
    super.initState();
    _resolveInitialScreen();
  }

  Future<void> _resolveInitialScreen() async {
    final user = await getIt<RestoreSessionUseCase>().execute();
    if (!mounted) return;
    // Si hay usuario en sesión entra directo al catálogo; de lo contrario al login.
    AppRoutes._clearAndPush(
      context,
      user != null ? AppRoutes.main() : AppRoutes.login(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
