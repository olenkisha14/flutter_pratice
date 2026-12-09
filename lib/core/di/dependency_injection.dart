import 'package:recipe_app/core/app_database.dart';
import 'package:recipe_app/core/authorized_http.dart';
import 'package:recipe_app/core/session_storage.dart';
import 'package:get_it/get_it.dart';

import 'package:recipe_app/features/auth/application/get_current_user_use_case.dart';
import 'package:recipe_app/features/auth/application/login_use_case.dart';
import 'package:recipe_app/features/auth/application/logout_use_case.dart';
import 'package:recipe_app/features/auth/application/restore_session_use_case.dart';
import 'package:recipe_app/features/auth/domain/auth_repository.dart';
import 'package:recipe_app/features/auth/infrastructure/remote/auth_api.dart';
import 'package:recipe_app/features/auth/infrastructure/auth_repository_impl.dart';
import 'package:recipe_app/features/auth/presentation/login_view_model.dart';

import 'package:recipe_app/features/recipes/application/get_recipe_by_id_use_case.dart';
import 'package:recipe_app/features/recipes/application/get_recipes_use_case.dart';
import 'package:recipe_app/features/recipes/domain/recipe_repository.dart';
import 'package:recipe_app/features/recipes/infrastructure/recipe_repository_impl.dart';
import 'package:recipe_app/features/recipes/infrastructure/local/recipe_dao.dart';
import 'package:recipe_app/features/recipes/infrastructure/remote/recipe_api.dart';
import 'package:recipe_app/features/recipes/presentation/home_view_model.dart';
import 'package:recipe_app/features/recipes/presentation/recipe_detail_view_model.dart';

import 'package:recipe_app/features/saved/application/get_saved_recipes_use_case.dart';
import 'package:recipe_app/features/saved/application/is_saved_use_case.dart';
import 'package:recipe_app/features/saved/application/set_saved_use_case.dart';
import 'package:recipe_app/features/saved/domain/saved_recipe_repository.dart';
import 'package:recipe_app/features/saved/infrastructure/local/saved_recipe_dao.dart';
import 'package:recipe_app/features/saved/infrastructure/saved_recipe_repository_impl.dart';
import 'package:recipe_app/features/saved/presentation/saved_recipes_view_model.dart';


final getIt = GetIt.instance;


Future<void> setupDependencies() async {
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  final session = SessionStorage();
  await session.load(); 
  getIt.registerSingleton<SessionStorage>(session);

  getIt.registerLazySingleton<AuthorizedHttp>(
    () => AuthorizedHttp(session: getIt<SessionStorage>()),
  );

  getIt.registerLazySingleton<AuthApi>(() => AuthApi());
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      api: getIt<AuthApi>(),
      session: getIt<SessionStorage>(),
    ),
  );
  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(repository: getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(repository: getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<GetCurrentUserUseCase>(
    () => GetCurrentUserUseCase(repository: getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<RestoreSessionUseCase>(
    () => RestoreSessionUseCase(
      repository: getIt<AuthRepository>(),
      validateWithServer: false,
    ),
  );
  getIt.registerFactory<LoginViewModel>(
    () => LoginViewModel(loginUseCase: getIt<LoginUseCase>()),
  );
  



  getIt.registerLazySingleton<RecipeApi>(() => RecipeApi());

  getIt.registerLazySingleton<RecipeDao>(
    () => RecipeDao(database: getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<RecipeRepository>(
    () => RecipeRepositoryImpl(api: getIt<RecipeApi>(), dao: getIt<RecipeDao>()),
  );
  getIt.registerLazySingleton<GetRecipesUseCase>(
    () => GetRecipesUseCase(repository: getIt<RecipeRepository>()),
  );
  getIt.registerLazySingleton<GetRecipeByIdUseCase>(
    () => GetRecipeByIdUseCase(repository: getIt<RecipeRepository>()),
  );
 



  getIt.registerLazySingleton<SavedRecipeDao>(
    () => SavedRecipeDao(database: getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<SavedRecipeRepository>(
    () => SavedRecipeRepositoryImpl(dao: getIt<SavedRecipeDao>()),
  );
  getIt.registerLazySingleton<GetSavedRecipesUseCase>(
    () => GetSavedRecipesUseCase(repository: getIt<SavedRecipeRepository>()),
  );
  getIt.registerLazySingleton<IsSavedUseCase>(
    () => IsSavedUseCase(repository: getIt<SavedRecipeRepository>()),
  );
  getIt.registerLazySingleton<SetSavedUseCase>(
    () => SetSavedUseCase(repository: getIt<SavedRecipeRepository>()),
  );
  getIt.registerFactory<SavedRecipesViewModel>(
    () => SavedRecipesViewModel(
      getSavedRecipesUseCase: getIt<GetSavedRecipesUseCase>(),
      setSavedUseCase: getIt<SetSavedUseCase>(),
    ),
  );

  getIt.registerFactory<HomeViewModel>(
    () => HomeViewModel(
      getRecipesUseCase: getIt<GetRecipesUseCase>(),
      

      loadSavedIds: () async => {
        for (final recipe in await getIt<GetSavedRecipesUseCase>().execute())
          recipe.id,
      },
      setSaved: getIt<SetSavedUseCase>().execute,
    ),
  );
  getIt.registerFactory<RecipeDetailViewModel>(
    () => RecipeDetailViewModel(
      getRecipeByIdUseCase: getIt<GetRecipeByIdUseCase>(),

      isSaved: getIt<IsSavedUseCase>().execute,
      setSaved: getIt<SetSavedUseCase>().execute,

    ),
  );
}