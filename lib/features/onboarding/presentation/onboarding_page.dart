import 'package:flutter/material.dart';

/// Pantalla de bienvenida puramente visual (no usa ViewModel ni guarda estado).
/// Se muestra al iniciar la app: portada, descripción y botón de entrada.
///
/// La navegación se delega mediante `onStart` para que `app_routes.dart` decida
/// si corresponde ir a MainPage (sesión activa) o LoginPage.
///
/// 🔌 ONBOARDING — para quitarla: en `main.dart` usa `home: AppRoutes.startPage()`,
/// borra `onboarding()` y su import en `app_routes.dart`, y esta carpeta.
class OnboardingPage extends StatelessWidget {
  final void Function(BuildContext context) onStart;

  const new({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  clipBehavior: Clip.antiAlias,
                  // ⚠️ CAMBIA: imagen de portada. Puedes usar un asset local en assets/images/
                  // o reemplazar por Image.network('https://...', fit: BoxFit.cover).
                  child: Image.asset(
                    'assets/images/onboarding.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.pets_outlined,
                      size: 96,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ),
              // ⚠️ CAMBIA: textos del onboarding.
              Text(
                '¡Hola! Te damos la bienvenida',
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Descubre artículos disponibles, guarda tus preferidos y gestiona '
                'tu pedido en pocos pasos.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              FilledButton.icon(
                onPressed: () => onStart(context),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Empezar ahora'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
