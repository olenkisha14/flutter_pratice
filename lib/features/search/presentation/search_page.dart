import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// Se reutiliza ItemCard para mantener consistencia visual con el catálogo principal.
import 'package:flutter_practice/features/items/presentation/item_card.dart';
import 'package:flutter_practice/features/search/presentation/search_state.dart';
import 'package:flutter_practice/features/search/presentation/search_view_model.dart';

/// Pestaña de búsqueda con historial persistido en SQLite y consulta al API.
/// La navegación al detalle se delega a `MainPage` vía `onItemTap`.
class SearchPage extends StatefulWidget {
  final SearchViewModel viewModel;
  final void Function(int itemId) onItemTap;

  const new({super.key, required this.viewModel, required this.onItemTap});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final _controller = TextEditingController(
    text: widget.viewModel.state.query,
  );

  @override
  void initState() {
    super.initState();
    widget.viewModel.loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Tocar una búsqueda del historial: la escribe en la barra y busca.
  void _useHistory(String query) {
    _controller.text = query;
    widget.viewModel.submit(query);
  }

  void _clearText() {
    _controller.clear();
    widget.viewModel.onQueryChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: false,
          textInputAction: TextInputAction.search,
          // ⚠️ CAMBIA: texto de ayuda según qué se busca (libros, canciones...).
          decoration: InputDecoration(
            hintText: '¿Qué estás buscando?',
            prefixIcon: const Icon(Icons.search),
            border: InputBorder.none,
            suffixIcon: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _controller.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      onPressed: _clearText,
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          onChanged: widget.viewModel.onQueryChanged,
          onSubmitted: widget.viewModel.submit,
        ),
      ),
      body: BlocBuilder<SearchViewModel, SearchState>(
        bloc: widget.viewModel,
        builder: (context, state) =>
            state.showHistory ? _buildHistory(state) : _buildResults(state),
      ),
    );
  }

  Widget _buildHistory(SearchState state) {
    if (state.history.isEmpty) {
      return const Center(child: Text('Escribe una palabra clave para buscar'));
    }
    return ListView(
      children: [
        ListTile(
          title: Text(
            'Historial reciente',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          trailing: TextButton(
            onPressed: widget.viewModel.clearHistory,
            child: const Text('Limpiar'),
          ),
        ),
        for (final query in state.history)
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(query),
            onTap: () => _useHistory(query),
            trailing: IconButton(
              tooltip: 'Eliminar del historial',
              onPressed: () => widget.viewModel.deleteFromHistory(query),
              icon: const Icon(Icons.close),
            ),
          ),
      ],
    );
  }

  Widget _buildResults(SearchState state) {
    if (state.isSearching && state.results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final errorMessage = state.errorMessage;
    if (errorMessage != null) {
      return Center(child: Text(errorMessage));
    }
    if (state.results.isEmpty) {
      return Center(child: Text('No hubo coincidencias para "${state.query}"'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: state.results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = state.results[index];
        return ItemCard(
          item: item,
          onTap: () {
            widget.viewModel.rememberCurrentQuery();
            widget.onItemTap(item.id);
          },
        );
      },
    );
  }
}
