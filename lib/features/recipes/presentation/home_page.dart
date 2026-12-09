import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/recipes/presentation/home_state.dart';
import 'package:recipe_app/features/recipes/presentation/home_view_model.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_card.dart';


class HomePage extends StatefulWidget {
  final HomeViewModel viewModel;
  final void Function(int itemId) onRecipeTap;

 
  final String? userName;

  final VoidCallback? onLogout;

  const new({
    super.key,
    required this.viewModel,
    required this.onRecipeTap,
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
        listenWhen: (previous, current) => current.message != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
        },
        builder: (context, state) {
          return Column(
            children: [
              Expanded(child: _buildCatalogList(state)),
            ],
          );
        },
      ),
    );
  }


  Widget _buildCatalogList(HomeState state) {
    if (state.isLoading && state.recipes.isEmpty) {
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
      child: state.recipes.isEmpty
          ? ListView(
              // Se usa ListView en lugar de Center para mantener activo el gesto de RefreshIndicator.
              children: const [
                SizedBox(height: 120),
                Center(child: Text('No se encontraron productos')),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: state.recipes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final recipe = state.recipes[index];
                return RecipeCard(
                  recipe: recipe,
                  onTap: () => widget.onRecipeTap(recipe.id),
                  trailing: _buildActionButtons(state, recipe),
                );
              },
            ),
    );
  }


  Widget? _buildActionButtons(HomeState state, Recipe recipe) {
    final viewModel = widget.viewModel;
    final isSaved = state.savedIds.contains(recipe.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (viewModel.canSave)
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: isSaved ? 'Quitar de guardados' : 'Guardar localmente',
            onPressed: () => viewModel.toggleSaved(recipe),
            icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
          ),
      ],
    );
  }
}