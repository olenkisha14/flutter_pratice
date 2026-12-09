import 'package:flutter/material.dart';
import 'package:recipe_app/core/di/dependency_injection.dart';
import 'package:recipe_app/features/main/app_tab.dart';
import 'package:recipe_app/features/auth/application/get_current_user_use_case.dart';
import 'package:recipe_app/features/recipes/presentation/home_page.dart';
import 'package:recipe_app/features/recipes/presentation/home_view_model.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_detail_page.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_detail_view_model.dart';
import 'package:recipe_app/features/saved/presentation/saved_recipes_page.dart';
import 'package:recipe_app/features/saved/presentation/saved_recipes_view_model.dart';


class MainPage extends StatefulWidget {
  final void Function(BuildContext context)? onLogout;

  const new({super.key, this.onLogout});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  late final List<AppTab> _tabs = [
    _homeTab(),
    _savedTab(),
  ];

  AppTab _homeTab() {

    final viewModel = getIt<HomeViewModel>();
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
        onRecipeTap: openDetail,
        userName: user?.firstName,
        onLogout: onLogout == null ? null : () => onLogout(context),
      ),
      dispose: viewModel.close,
    );
  }

  AppTab _savedTab() {
    final viewModel = getIt<SavedRecipesViewModel>();
    return AppTab(
      destination: const NavigationDestination(
        icon: Icon(Icons.bookmark_border),
        selectedIcon: Icon(Icons.bookmark),
        label: 'Guardados',
      ),
      buildPage: (openDetail) =>
          SavedRecipesPage(viewModel: viewModel, onRecipeTap: openDetail),
      onReturnFromDetail: viewModel.loadSaved,
      dispose: viewModel.close,
    );
  }

  
  // Navegación hacia la pantalla de detalle de un ítem
  Future<void> _openDetail(int recipeId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailPage(
          viewModel: getIt<RecipeDetailViewModel>(),
          recipeId: recipeId,
        ),
      ),
    );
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
      body: _tabs[_selectedIndex].buildPage(_openDetail),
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