import 'package:flutter/material.dart';
import 'package:flutter_practice/core/di/dependency_injection.dart';
import 'package:flutter_practice/features/main/app_tab.dart';
// 🔌 AUTH (saludo)
import 'package:flutter_practice/features/auth/application/get_current_user_use_case.dart';
// 🔌 ITEMS (home + detalle) — feature base
import 'package:flutter_practice/features/items/presentation/home_page.dart';
import 'package:flutter_practice/features/items/presentation/home_view_model.dart';
import 'package:flutter_practice/features/items/presentation/item_detail_page.dart';
import 'package:flutter_practice/features/items/presentation/item_detail_view_model.dart';
// 🔌 SEARCH
import 'package:flutter_practice/features/search/presentation/search_page.dart';
import 'package:flutter_practice/features/search/presentation/search_view_model.dart';
// 🔌 FAVORITES
import 'package:flutter_practice/features/favorites/presentation/favorites_page.dart';
import 'package:flutter_practice/features/favorites/presentation/favorites_view_model.dart';
// 🔌 SAVED
import 'package:flutter_practice/features/saved/presentation/saved_items_page.dart';
import 'package:flutter_practice/features/saved/presentation/saved_items_view_model.dart';
// 🔌 CART
import 'package:flutter_practice/features/cart/presentation/cart_page.dart';
import 'package:flutter_practice/features/cart/presentation/cart_view_model.dart';
// 🔌 COMMENTS
import 'package:flutter_practice/features/comments/presentation/comments_section.dart';
import 'package:flutter_practice/features/comments/presentation/comments_view_model.dart';

/// Pantalla principal con barra de navegación inferior.
///
/// Es la encargada de instanciar el ViewModel de cada pestaña mediante `getIt`
/// y coordinar la navegación hacia `ItemDetailPage`. Las features individuales
/// permanecen aisladas entre sí.
///
/// Cómo quitar una pestaña (por ejemplo, Cart):
///   1. Elimina su entrada en `_tabs`.
///   2. Borra el método `_cartTab()` y sus imports marcados con 🔌 CART.
///   3. Busca "🔌 CART" en todo el proyecto: no debe quedar ninguno.
///
/// Cómo agregar una pestaña nueva:
///   1. Crea un método `_nuevaTab()` tomando como base uno existente.
///   2. Añádelo a la lista `_tabs` en la posición deseada.
class MainPage extends StatefulWidget {
  /// 🔌 AUTH: acción de cierre de sesión provista por `app_routes.dart`. Si es null, no se muestra el botón.
  final void Function(BuildContext context)? onLogout;

  const new({super.key, this.onLogout});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  // ⚠️ CAMBIA: tabs de la barra inferior, en el orden en que se ven.
  late final List<AppTab> _tabs = [
    _homeTab(),
    _searchTab(),
    _favoritesTab(),
    _savedTab(),
    _cartTab(),
  ];

  // ═══════════════ 🔌 ITEMS: HOME (catálogo principal) ═══════════════
  AppTab _homeTab() {
    // registerFactory: esta pantalla controla el ciclo de vida del ViewModel y lo cierra en dispose.
    final viewModel = getIt<HomeViewModel>();
    // 🔌 AUTH: usuario actual para el saludo. Sin auth → borra esta línea y `userName`.
    final user = getIt<GetCurrentUserUseCase>().execute();
    final onLogout = widget.onLogout;
    return AppTab(
      destination: const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Inicio',
      ),
      buildPage: (openDetail) => HomePage(
        viewModel: viewModel,
        onItemTap: openDetail,
        userName: user?.firstName,
        onLogout: onLogout == null ? null : () => onLogout(context),
      ),
      // Al regresar del detalle pudieron cambiar favoritos o guardados; sincroniza los íconos.
      onReturnFromDetail: viewModel.refreshMarks,
      dispose: viewModel.close,
    );
  }

  // ═══════════════ 🔌 SEARCH ═══════════════
  AppTab _searchTab() {
    final viewModel = getIt<SearchViewModel>();
    return AppTab(
      destination: const NavigationDestination(
        icon: Icon(Icons.search_outlined),
        selectedIcon: Icon(Icons.search),
        label: 'Buscar',
      ),
      buildPage: (openDetail) =>
          SearchPage(viewModel: viewModel, onItemTap: openDetail),
      dispose: viewModel.close,
    );
  }

  // ═══════════════ 🔌 FAVORITES (API, por cuenta) ═══════════════
  AppTab _favoritesTab() {
    final viewModel = getIt<FavoritesViewModel>();
    return AppTab(
      destination: const NavigationDestination(
        icon: Icon(Icons.favorite_border),
        selectedIcon: Icon(Icons.favorite),
        label: 'Favoritos',
      ),
      buildPage: (openDetail) =>
          FavoritesPage(viewModel: viewModel, onItemTap: openDetail),
      // Refresca la lista al volver por si se agregó o quitó algún favorito en el detalle.
      onReturnFromDetail: viewModel.loadFavorites,
      dispose: viewModel.close,
    );
  }

  // ═══════════════ 🔌 SAVED (sqflite) ═══════════════
  AppTab _savedTab() {
    final viewModel = getIt<SavedItemsViewModel>();
    return AppTab(
      destination: const NavigationDestination(
        icon: Icon(Icons.bookmark_border),
        selectedIcon: Icon(Icons.bookmark),
        label: 'Guardados',
      ),
      buildPage: (openDetail) =>
          SavedItemsPage(viewModel: viewModel, onItemTap: openDetail),
      // Refresca los elementos guardados al regresar del detalle.
      onReturnFromDetail: viewModel.loadSaved,
      dispose: viewModel.close,
    );
  }

  // ═══════════════ 🔌 CART ═══════════════
  AppTab _cartTab() {
    final viewModel = getIt<CartViewModel>();
    return AppTab(
      destination: const NavigationDestination(
        icon: Icon(Icons.shopping_bag_outlined),
        selectedIcon: Icon(Icons.shopping_bag),
        label: 'Carrito',
      ),
      // CartPage no navega al detalle, por eso omite el parámetro con `_`.
      buildPage: (_) => CartPage(viewModel: viewModel),
      // Recarga el carrito al volver por si se añadieron unidades desde el detalle.
      onReturnFromDetail: viewModel.loadCart,
      dispose: viewModel.close,
    );
  }

  // Navegación hacia la pantalla de detalle de un ítem
  Future<void> _openDetail(int itemId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ItemDetailPage(
          viewModel: getIt<ItemDetailViewModel>(),
          itemId: itemId,
          // 🔌 COMMENTS: sin comentarios → borra el parámetro `commentsBuilder` (y sus imports).
          commentsBuilder: (itemId) => CommentsSection(
            viewModel: getIt<CommentsViewModel>(),
            itemId: itemId,
          ),
        ),
      ),
    );
    // Notifica a todas las pestañas que regresó del detalle por si requieren actualizar datos.
    for (final tab in _tabs) {
      tab.onReturnFromDetail?.call();
    }
  }

  @override
  void dispose() {
    for (final tab in _tabs) {
      tab.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Al cambiar de índice se reconstruye la vista activa y su initState vuelve a consultar datos.
      body: _tabs[_selectedIndex].buildPage(_openDetail),
      // NavigationBar requiere al menos 2 destinos; si solo hay 1 pestaña, se oculta.
      bottomNavigationBar: _tabs.length < 2
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              labelBehavior:
                  NavigationDestinationLabelBehavior.onlyShowSelected,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [for (final tab in _tabs) tab.destination],
            ),
    );
  }
}
