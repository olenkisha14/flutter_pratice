import 'package:flutter/material.dart';

/// Callback para navegar al detalle de un elemento. MainPage lo inyecta en cada
/// pestaña para mantener las features desacopladas entre sí.
typedef OpenItemDetail = void Function(int itemId);

/// Agrupa toda la configuración necesaria para una pestaña de MainPage.
///
/// Centralizar destino, constructor de vista, recarga y liberación en un único
/// objeto permite añadir o quitar pestañas simplemente editando `_tabs`.
class AppTab {
  /// Ícono y etiqueta que se muestran en la barra de navegación inferior.
  final NavigationDestination destination;

  /// Construye la pantalla asociada; recibe `openDetail` si necesita abrir el detalle.
  final Widget Function(OpenItemDetail openDetail) buildPage;

  /// Se ejecuta al regresar desde la pantalla de detalle para refrescar estados (ej. favoritos/carrito).
  final VoidCallback? onReturnFromDetail;

  /// Libera los recursos asociados a la pestaña (habitualmente `viewModel.close`).
  final VoidCallback dispose;

  const AppTab({
    required this.destination,
    required this.buildPage,
    required this.dispose,
    this.onReturnFromDetail,
  });
}
