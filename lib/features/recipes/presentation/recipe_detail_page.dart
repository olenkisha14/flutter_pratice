import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/recipes/domain/recipe.dart';
import 'package:recipe_app/features/recipes/presentation/bullet_list.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_detail_state.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_detail_view_model.dart';

class RecipeDetailPage extends StatefulWidget {
  final RecipeDetailViewModel viewModel;
  final int recipeId;

  const new({
    super.key,
    required this.viewModel,
    required this.recipeId,
  });

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {

  @override
  void initState() {
    super.initState();
    widget.viewModel.loadRecipe(widget.recipeId);
  }

  @override
  void dispose() {
    widget.viewModel.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RecipeDetailViewModel, RecipeDetailState>(
      bloc: widget.viewModel,
      listenWhen: (previous, current) => current.message != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.message!)));
      },
      builder: (context, state) {
        final recipe = state.recipe;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalle'),
            actions: [
              if (recipe != null && widget.viewModel.canSave)
                IconButton(
                  tooltip: state.isSaved ? 'Quitar de guardados' : 'Guardar',
                  onPressed: widget.viewModel.toggleSaved,
                  icon: Icon(
                    state.isSaved ? Icons.bookmark : Icons.bookmark_border,
                  ),
                ),
            ],
          ),
          body: _buildBody(context, state),
          
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, RecipeDetailState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final recipe = state.recipe;
    if (recipe == null) {
      return Center(child: Text(state.errorMessage ?? 'Recipe no encontrado'));
    }
    return _buildContent(context, recipe, state);
  }

  Widget _buildContent(BuildContext context, Recipe recipe, RecipeDetailState state) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 1,
            child: Image.network(recipe.image, fit: BoxFit.cover),
           ),
         ),

        const SizedBox(height: 16),
        Text(
          recipe.name,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          recipe.cuisine,
          style: textTheme.titleMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          recipe.difficulty,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          recipe.prepTimeMinutes.toString(),
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          recipe.cookTimeMinutes.toString(),
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          recipe.caloriesPerServing.toString(),
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          recipe.rating.toString(),
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          recipe.servings.toString(),
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'S/ ${recipe.rating.toStringAsFixed(2)}',
          style: textTheme.headlineSmall?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        

        const Divider(height: 32),
        if (recipe.ingredients.isNotEmpty) ...[
          const SizedBox(height: 16),
          BulletList(title: 'Ingredientes', items: recipe.ingredients),
        ],
        if (recipe.instructions.isNotEmpty) ...[
          const SizedBox(height: 16),
          BulletList(title: 'Instruciones', items: recipe.instructions),
        ],
        
      ],
    );
  }
}