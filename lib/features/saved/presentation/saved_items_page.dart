import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// Reutiliza `ItemCard` y la entidad `Item` provenientes de la feature `items`.
import 'package:flutter_practice/features/items/presentation/item_card.dart';
import 'package:flutter_practice/features/saved/presentation/saved_items_state.dart';
import 'package:flutter_practice/features/saved/presentation/saved_items_view_model.dart';

/// 🔌 SAVED — pestaña de elementos guardados en almacenamiento local (SQLite, sin conexión).
/// Al tocar un elemento notifica a `MainPage` vía `onItemTap`.
class SavedItemsPage extends StatefulWidget {
  final SavedItemsViewModel viewModel;
  final void Function(int itemId) onItemTap;

  const new({super.key, required this.viewModel, required this.onItemTap});

  @override
  State<SavedItemsPage> createState() => _SavedItemsPageState();
}

class _SavedItemsPageState extends State<SavedItemsPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Elementos Guardados')), // ⚠️ CAMBIA
      body: BlocBuilder<SavedItemsViewModel, SavedItemsState>(
        bloc: widget.viewModel,
        builder: (context, state) {
          return switch (state) {
            SavedItemsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            SavedItemsFailure(:final message) => Center(child: Text(message)),
            SavedItemsSuccess(:final items) when items.isEmpty => const Center(
              child: Text(
                'Guarda elementos desde el detalle para verlos aquí',
              ),
            ),
            SavedItemsSuccess(:final items) => ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                return Dismissible(
                  key: ValueKey(item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: const Icon(Icons.delete_outline),
                  ),
                  onDismissed: (_) => widget.viewModel.remove(item),
                  child: ItemCard(
                    item: item,
                    onTap: () => widget.onItemTap(item.id),
                    trailing: IconButton(
                      onPressed: () => widget.viewModel.remove(item),
                      icon: const Icon(Icons.bookmark_remove_outlined),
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
