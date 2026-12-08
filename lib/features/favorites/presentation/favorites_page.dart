import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/favorites/presentation/favorites_state.dart';
import 'package:flutter_practice/features/favorites/presentation/favorites_view_model.dart';
// Se apoya en `ItemCard` de la feature base `items` para renderizar cada favorito.
import 'package:flutter_practice/features/items/presentation/item_card.dart';

/// Pestaña de favoritos asociados a la cuenta del usuario.
/// Delega la apertura del detalle a `MainPage` mediante `onItemTap`.
class FavoritesPage extends StatefulWidget {
  final FavoritesViewModel viewModel;
  final void Function(int itemId) onItemTap;

  const new({super.key, required this.viewModel, required this.onItemTap});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Favoritos')), // ⚠️ CAMBIA
      body: BlocBuilder<FavoritesViewModel, FavoritesState>(
        bloc: widget.viewModel,
        builder: (context, state) {
          return switch (state) {
            FavoritesLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            FavoritesFailure(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Text(message),
                  FilledButton.tonal(
                    onPressed: widget.viewModel.loadFavorites,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
            FavoritesSuccess(:final favorites) when favorites.isEmpty =>
              const Center(child: Text('Todavía no tienes favoritos guardados')),
            FavoritesSuccess(:final favorites) => ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = favorites[index];
                // Permite eliminar deslizando la tarjeta hacia la izquierda.
                return Dismissible(
                  key: ValueKey(item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: const Icon(Icons.delete_outline),
                  ),
                  onDismissed: (_) => widget.viewModel.removeFavorite(item.id),
                  child: ItemCard(
                    item: item,
                    onTap: () => widget.onItemTap(item.id),
                    trailing: IconButton(
                      onPressed: () => widget.viewModel.removeFavorite(item.id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                );
              },
            ),
          };
        },
      ),
    );
  }
}
