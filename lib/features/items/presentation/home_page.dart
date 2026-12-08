import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/presentation/home_state.dart';
import 'package:flutter_practice/features/items/presentation/home_view_model.dart';
import 'package:flutter_practice/features/items/presentation/item_card.dart';

/// Pantalla principal del catálogo con filtro por categoría y recarga deslizable.
/// Delega la navegación al detalle mediante `onItemTap` hacia `MainPage`.
class HomePage extends StatefulWidget {
  final HomeViewModel viewModel;
  final void Function(int itemId) onItemTap;

  /// Nombre del usuario autenticado para personalizar el título; si es null/vacío usa un título general.
  final String? userName;

  /// 🔌 AUTH: callback opcional para cerrar sesión desde el AppBar. Si es null, oculta el botón.
  final VoidCallback? onLogout;

  const new({
    super.key,
    required this.viewModel,
    required this.onItemTap,
    this.userName,
    this.onLogout,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.userName;
    final onLogout = widget.onLogout;

    return Scaffold(
      appBar: AppBar(
        // ⚠️ CAMBIA: título de la pantalla principal (saludo si hay usuario en sesión).
        title: Text(
          userName == null || userName.isEmpty
              ? 'Explorar'
              : 'Bienvenido, $userName',
        ),
        actions: [
          if (onLogout != null)
            IconButton(
              tooltip: 'Salir de la cuenta',
              onPressed: onLogout,
              icon: const Icon(Icons.logout_rounded),
            ),
        ],
      ),
      body: BlocConsumer<HomeViewModel, HomeState>(
        bloc: widget.viewModel,
        // Muestra mensajes transitorios (por ejemplo errores al marcar favorito o guardar) en un SnackBar.
        listenWhen: (previous, current) => current.message != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
        },
        builder: (context, state) {
          return Column(
            children: [
              if (state.categories.isNotEmpty) _buildCategoryBar(state),
              Expanded(child: _buildCatalogList(state)),
            ],
          );
        },
      ),
    );
  }

  // ⚠️ Barra de filtros por categoría. Si el enunciado no pide filtros, borra este
  // método y su uso arriba.
  Widget _buildCategoryBar(HomeState state) {
    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              showCheckmark: false,
              label: const Text('Todos'),
              selected: state.selectedCategory == null,
              onSelected: (_) => widget.viewModel.selectCategory(null),
            ),
          ),
          for (final category in state.categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                showCheckmark: false,
                label: Text(category),
                selected: state.selectedCategory == category,
                onSelected: (_) => widget.viewModel.selectCategory(category),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCatalogList(HomeState state) {
    if (state.isLoading && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final errorMessage = state.errorMessage;
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(errorMessage),
            FilledButton.tonal(
              onPressed: widget.viewModel.load,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    // Permite recargar el catálogo deslizando hacia abajo.
    return RefreshIndicator(
      onRefresh: widget.viewModel.load,
      child: state.items.isEmpty
          ? ListView(
              // Se usa ListView en lugar de Center para mantener activo el gesto de RefreshIndicator.
              children: const [
                SizedBox(height: 120),
                Center(child: Text('No se encontraron productos')),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = state.items[index];
                return ItemCard(
                  item: item,
                  onTap: () => widget.onItemTap(item.id),
                  trailing: _buildActionButtons(state, item),
                );
              },
            ),
    );
  }

  /// Renderiza los botones de favorito y guardado local si el DI habilitó dichas acciones.
  /// Cada botón depende de su línea 🔌 en CONEXIONES del DI: si se borra, desaparece solo.
  Widget? _buildActionButtons(HomeState state, Item item) {
    final viewModel = widget.viewModel;
    if (!viewModel.canFavorite && !viewModel.canSave) return null;
    final isFavorite = state.favoriteIds.contains(item.id);
    final isSaved = state.savedIds.contains(item.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 🔌 FAVORITES: acción de favorito remoto (API autenticada).
        if (viewModel.canFavorite)
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: isFavorite ? 'Quitar de favoritos' : 'Añadir a favoritos',
            onPressed: () => viewModel.toggleFavorite(item),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Theme.of(context).colorScheme.error : null,
            ),
          ),
        // 🔌 SAVED: acción de guardado local (SQLite).
        if (viewModel.canSave)
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: isSaved ? 'Quitar de guardados' : 'Guardar localmente',
            onPressed: () => viewModel.toggleSaved(item),
            icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
          ),
      ],
    );
  }
}
