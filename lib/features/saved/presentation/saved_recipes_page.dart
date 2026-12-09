import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_card.dart';
import 'package:recipe_app/features/saved/presentation/saved_recipes_state.dart';
import 'package:recipe_app/features/saved/presentation/saved_recipes_view_model.dart';

class SavedRecipesPage extends StatefulWidget {
  final SavedRecipesViewModel viewModel;
  final void Function(int recipeId) onRecipeTap;

  const new({super.key, required this.viewModel, required this.onRecipeTap});

  @override
  State<SavedRecipesPage> createState() => _SavedRecipesPageState();
}

class _SavedRecipesPageState extends State<SavedRecipesPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Elementos Guardados')), // ⚠️ CAMBIA
      body: BlocBuilder<SavedRecipesViewModel, SavedRecipesState>(
        bloc: widget.viewModel,
        builder: (context, state) {
          return switch (state) {
            SavedRecipesLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            SavedRecipesFailure(:final message) => Center(child: Text(message)),
            SavedRecipesSuccess(:final recipes) when recipes.isEmpty => const Center(
              child: Text(
                'Guarda elementos desde el detalle para verlos aquí',
              ),
            ),
            SavedRecipesSuccess(:final recipes) => ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: recipes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return Dismissible(
                  key: ValueKey(recipe.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: const Icon(Icons.delete_outline),
                  ),
                  onDismissed: (_) => widget.viewModel.remove(recipe),
                  child: RecipeCard(
                    recipe: recipe,
                    onTap: () => widget.onRecipeTap(recipe.id),
                    trailing: IconButton(
                      onPressed: () => widget.viewModel.remove(recipe),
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