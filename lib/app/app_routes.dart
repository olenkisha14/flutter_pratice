import 'package:flutter/material.dart';
import 'package:recipe_app/core/di/dependency_injection.dart';
import 'package:recipe_app/features/auth/application/logout_use_case.dart';
import 'package:recipe_app/features/auth/application/restore_session_use_case.dart';
import 'package:recipe_app/features/auth/presentation/login_page.dart';
import 'package:recipe_app/features/auth/presentation/login_view_model.dart';
import 'package:recipe_app/features/main/main_page.dart';
import 'package:recipe_app/features/onboarding/presentation/onboarding_page.dart';

class AppRoutes {
  AppRoutes._();


  static final navigatorKey = GlobalKey<NavigatorState>();
  static final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  static Widget onboarding() =>
      OnboardingPage(onStart: (context) => _clearAndPush(context, startPage()));

  static Widget startPage() => const SessionGate();

  static Widget login() => LoginPage(
    viewModel: getIt<LoginViewModel>(),
    onLoginSuccess: (context) => _clearAndPush(context, main()),
  );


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

  static void _clearAndPush(BuildContext context, Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => page),
      (_) => false,
    );
  }
}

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