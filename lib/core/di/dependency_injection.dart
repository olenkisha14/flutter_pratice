import 'package:flutter_practice/core/app_database.dart';
import 'package:flutter_practice/core/authorized_http.dart';
import 'package:flutter_practice/core/session_storage.dart';
import 'package:get_it/get_it.dart';
// 🔌 AUTH
import 'package:flutter_practice/features/auth/application/get_current_user_use_case.dart';
import 'package:flutter_practice/features/auth/application/login_use_case.dart';
import 'package:flutter_practice/features/auth/application/logout_use_case.dart';
import 'package:flutter_practice/features/auth/application/restore_session_use_case.dart';
import 'package:flutter_practice/features/auth/domain/auth_repository.dart';
import 'package:flutter_practice/features/auth/infrastructure/remote/auth_api.dart';
import 'package:flutter_practice/features/auth/infrastructure/auth_repository_impl.dart';
import 'package:flutter_practice/features/auth/presentation/login_view_model.dart';
// 🔌 REGISTER
import 'package:flutter_practice/features/auth/application/register_use_case.dart';
import 'package:flutter_practice/features/auth/presentation/register_view_model.dart';
// 🔌 ITEMS
import 'package:flutter_practice/features/items/application/get_categories_use_case.dart';
import 'package:flutter_practice/features/items/application/get_item_by_id_use_case.dart';
import 'package:flutter_practice/features/items/application/get_items_use_case.dart';
import 'package:flutter_practice/features/items/application/search_items_use_case.dart';
import 'package:flutter_practice/features/items/domain/item_repository.dart';
import 'package:flutter_practice/features/items/infrastructure/item_repository_impl.dart';
import 'package:flutter_practice/features/items/infrastructure/local/item_dao.dart';
import 'package:flutter_practice/features/items/infrastructure/remote/item_api.dart';
import 'package:flutter_practice/features/items/presentation/home_view_model.dart';
import 'package:flutter_practice/features/items/presentation/item_detail_view_model.dart';
// 🔌 SEARCH
import 'package:flutter_practice/features/search/application/clear_search_history_use_case.dart';
import 'package:flutter_practice/features/search/application/delete_search_query_use_case.dart';
import 'package:flutter_practice/features/search/application/get_search_history_use_case.dart';
import 'package:flutter_practice/features/search/application/save_search_query_use_case.dart';
import 'package:flutter_practice/features/search/domain/search_history_repository.dart';
import 'package:flutter_practice/features/search/infrastructure/local/search_history_dao.dart';
import 'package:flutter_practice/features/search/infrastructure/search_history_repository_impl.dart';
import 'package:flutter_practice/features/search/presentation/search_view_model.dart';
// 🔌 FAVORITES
import 'package:flutter_practice/features/favorites/application/get_favorites_use_case.dart';
import 'package:flutter_practice/features/favorites/application/is_favorite_use_case.dart';
import 'package:flutter_practice/features/favorites/application/set_favorite_use_case.dart';
import 'package:flutter_practice/features/favorites/domain/favorite_repository.dart';
import 'package:flutter_practice/features/favorites/infrastructure/remote/favorite_api.dart';
import 'package:flutter_practice/features/favorites/infrastructure/favorite_repository_impl.dart';
import 'package:flutter_practice/features/favorites/presentation/favorites_view_model.dart';
// 🔌 SAVED
import 'package:flutter_practice/features/saved/application/get_saved_items_use_case.dart';
import 'package:flutter_practice/features/saved/application/is_saved_use_case.dart';
import 'package:flutter_practice/features/saved/application/set_saved_use_case.dart';
import 'package:flutter_practice/features/saved/domain/saved_item_repository.dart';
import 'package:flutter_practice/features/saved/infrastructure/local/saved_item_dao.dart';
import 'package:flutter_practice/features/saved/infrastructure/saved_item_repository_impl.dart';
import 'package:flutter_practice/features/saved/presentation/saved_items_view_model.dart';
// 🔌 CART
import 'package:flutter_practice/features/cart/application/add_to_cart_use_case.dart';
import 'package:flutter_practice/features/cart/application/get_cart_use_case.dart';
import 'package:flutter_practice/features/cart/application/remove_from_cart_use_case.dart';
import 'package:flutter_practice/features/cart/application/update_cart_quantity_use_case.dart';
import 'package:flutter_practice/features/cart/domain/cart_repository.dart';
import 'package:flutter_practice/features/cart/infrastructure/remote/cart_api.dart';
import 'package:flutter_practice/features/cart/infrastructure/cart_repository_impl.dart';
import 'package:flutter_practice/features/cart/presentation/cart_view_model.dart';
// 🔌 COMMENTS
import 'package:flutter_practice/features/comments/application/add_comment_use_case.dart';
import 'package:flutter_practice/features/comments/application/get_comments_use_case.dart';
import 'package:flutter_practice/features/comments/domain/comment_repository.dart';
import 'package:flutter_practice/features/comments/infrastructure/remote/comment_api.dart';
import 'package:flutter_practice/features/comments/infrastructure/comment_repository_impl.dart';
import 'package:flutter_practice/features/comments/presentation/comments_view_model.dart';

/// Contenedor central de inyección de dependencias (GetIt).
/// Únicamente `core/di`, `main.dart`, `app_routes.dart` y pantallas raíz
/// como `MainPage` resuelven instancias desde `getIt`.
final getIt = GetIt.instance;

/// Registro ordenado por capa en cada módulo:
///   Fuente de datos (API/DAO) -> RepositoryImpl (como contrato) -> UseCases -> ViewModel.
///
/// Los ViewModels (Cubit) se registran con `registerFactory` para entregar una
/// instancia nueva por pantalla y cerrarla en `dispose()`, evitando errores de
/// estado al volver a abrir una vista.
///
/// Para desactivar una feature (por ejemplo, Cart):
///   1. Elimina sus imports `// 🔌 CART` y su bloque `═══ 🔌 CART ═══ … FIN CART`.
///   2. Quita sus líneas `// 🔌 CART` en la sección de conexiones entre features.
///   3. Retira su pestaña en `MainPage` y elimina su carpeta en `features/`.
///   4. Busca "🔌 CART" en todo el proyecto: no debe quedar ninguno.
///
/// Es `async` porque recupera la sesión persistida antes de iniciar la UI.
Future<void> setupDependencies() async {
  // ════════════════ CORE (no borrar) ════════════════
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  final session = SessionStorage();
  await session.load(); // Carga el token y datos de usuario guardados en disco.
  getIt.registerSingleton<SessionStorage>(session);

  // Cliente HTTP autenticado para rutas protegidas (cart, favorites, comments).
  getIt.registerLazySingleton<AuthorizedHttp>(
    () => AuthorizedHttp(session: getIt<SessionStorage>()),
  );

  // ════════════════ 🔌 AUTH ════════════════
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
  // 🔌 MODO DE SESIÓN (elige UNO):
  //   validateWithServer: false -> valida únicamente presencia local (sin llamar a /me).
  //   validateWithServer: true  -> verifica el token contra GET /api/users/me.
  getIt.registerLazySingleton<RestoreSessionUseCase>(
    () => RestoreSessionUseCase(
      repository: getIt<AuthRepository>(),
      validateWithServer: false,
    ),
  );
  getIt.registerFactory<LoginViewModel>(
    () => LoginViewModel(loginUseCase: getIt<LoginUseCase>()),
  );
  // ════════════════ FIN AUTH ════════════════

  // ════════════════ 🔌 REGISTER ════════════════
  // Si no se necesita registro, elimina este bloque, sus imports y `onRegisterTap`
  // en app_routes.dart. El enlace "Crear cuenta" desaparece solo.
  getIt.registerLazySingleton<RegisterUseCase>(
    () => RegisterUseCase(repository: getIt<AuthRepository>()),
  );
  getIt.registerFactory<RegisterViewModel>(
    () => RegisterViewModel(registerUseCase: getIt<RegisterUseCase>()),
  );
  // ════════════════ FIN REGISTER ════════════════

  // ════════════════ 🔌 ITEMS (feature base: catálogo + detalle) ════════════════
  // Otras features como search y favorites reutilizan `Item`, `ItemCard` e `ItemDto`.
  getIt.registerLazySingleton<ItemApi>(() => ItemApi());
  // Caché local en SQLite para búsquedas offline / tipo LIKE.
  // Sin caché → borra ItemDao aquí y deja ItemRepositoryImpl solo con `api`.
  getIt.registerLazySingleton<ItemDao>(
    () => ItemDao(database: getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<ItemRepository>(
    () => ItemRepositoryImpl(api: getIt<ItemApi>(), dao: getIt<ItemDao>()),
  );
  getIt.registerLazySingleton<GetItemsUseCase>(
    () => GetItemsUseCase(repository: getIt<ItemRepository>()),
  );
  getIt.registerLazySingleton<GetItemByIdUseCase>(
    () => GetItemByIdUseCase(repository: getIt<ItemRepository>()),
  );
  getIt.registerLazySingleton<GetCategoriesUseCase>(
    () => GetCategoriesUseCase(repository: getIt<ItemRepository>()),
  );
  getIt.registerLazySingleton<SearchItemsUseCase>(
    () => SearchItemsUseCase(repository: getIt<ItemRepository>()),
  );
  // HomeViewModel e ItemDetailViewModel están en CONEXIONES (al final):
  // reciben acciones de favorites, saved y cart.
  // ════════════════ FIN ITEMS ════════════════

  // ════════════════ 🔌 SEARCH (historial en SQLite) ════════════════
  getIt.registerLazySingleton<SearchHistoryDao>(
    () => SearchHistoryDao(appDatabase: getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<SearchHistoryRepository>(
    () => SearchHistoryRepositoryImpl(dao: getIt<SearchHistoryDao>()),
  );
  getIt.registerLazySingleton<GetSearchHistoryUseCase>(
    () => GetSearchHistoryUseCase(repository: getIt<SearchHistoryRepository>()),
  );
  getIt.registerLazySingleton<SaveSearchQueryUseCase>(
    () => SaveSearchQueryUseCase(repository: getIt<SearchHistoryRepository>()),
  );
  getIt.registerLazySingleton<DeleteSearchQueryUseCase>(
    () =>
        DeleteSearchQueryUseCase(repository: getIt<SearchHistoryRepository>()),
  );
  getIt.registerLazySingleton<ClearSearchHistoryUseCase>(
    () =>
        ClearSearchHistoryUseCase(repository: getIt<SearchHistoryRepository>()),
  );
  getIt.registerFactory<SearchViewModel>(
    () => SearchViewModel(
      searchItemsUseCase: getIt<SearchItemsUseCase>(),
      getSearchHistoryUseCase: getIt<GetSearchHistoryUseCase>(),
      saveSearchQueryUseCase: getIt<SaveSearchQueryUseCase>(),
      deleteSearchQueryUseCase: getIt<DeleteSearchQueryUseCase>(),
      clearSearchHistoryUseCase: getIt<ClearSearchHistoryUseCase>(),
    ),
  );
  // ════════════════ FIN SEARCH ════════════════

  // ════════════════ 🔌 FAVORITES (API, por cuenta) ════════════════
  getIt.registerLazySingleton<FavoriteApi>(
    () => FavoriteApi(http: getIt<AuthorizedHttp>()),
  );
  getIt.registerLazySingleton<FavoriteRepository>(
    () => FavoriteRepositoryImpl(api: getIt<FavoriteApi>()),
  );
  getIt.registerLazySingleton<GetFavoritesUseCase>(
    () => GetFavoritesUseCase(repository: getIt<FavoriteRepository>()),
  );
  getIt.registerLazySingleton<IsFavoriteUseCase>(
    () => IsFavoriteUseCase(repository: getIt<FavoriteRepository>()),
  );
  getIt.registerLazySingleton<SetFavoriteUseCase>(
    () => SetFavoriteUseCase(repository: getIt<FavoriteRepository>()),
  );
  getIt.registerFactory<FavoritesViewModel>(
    () => FavoritesViewModel(
      getFavoritesUseCase: getIt<GetFavoritesUseCase>(),
      setFavoriteUseCase: getIt<SetFavoriteUseCase>(),
    ),
  );
  // ════════════════ FIN FAVORITES ════════════════

  // ════════════════ 🔌 SAVED (sqflite, tab "Guardados" + 🔖) ════════════════
  // Para quitarlo: este bloque, sus imports, la línea 🔌 SAVED en CONEXIONES,
  // su tab en MainPage, la carpeta features/saved/ y la tabla saved_items.
  getIt.registerLazySingleton<SavedItemDao>(
    () => SavedItemDao(database: getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<SavedItemRepository>(
    () => SavedItemRepositoryImpl(dao: getIt<SavedItemDao>()),
  );
  getIt.registerLazySingleton<GetSavedItemsUseCase>(
    () => GetSavedItemsUseCase(repository: getIt<SavedItemRepository>()),
  );
  getIt.registerLazySingleton<IsSavedUseCase>(
    () => IsSavedUseCase(repository: getIt<SavedItemRepository>()),
  );
  getIt.registerLazySingleton<SetSavedUseCase>(
    () => SetSavedUseCase(repository: getIt<SavedItemRepository>()),
  );
  getIt.registerFactory<SavedItemsViewModel>(
    () => SavedItemsViewModel(
      getSavedItemsUseCase: getIt<GetSavedItemsUseCase>(),
      setSavedUseCase: getIt<SetSavedUseCase>(),
    ),
  );
  // ════════════════ FIN SAVED ════════════════

  // ════════════════ 🔌 CART (API con token) ════════════════
  getIt.registerLazySingleton<CartApi>(
    () => CartApi(http: getIt<AuthorizedHttp>()),
  );
  getIt.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(api: getIt<CartApi>()),
  );
  getIt.registerLazySingleton<GetCartUseCase>(
    () => GetCartUseCase(repository: getIt<CartRepository>()),
  );
  getIt.registerLazySingleton<AddToCartUseCase>(
    () => AddToCartUseCase(repository: getIt<CartRepository>()),
  );
  getIt.registerLazySingleton<UpdateCartQuantityUseCase>(
    () => UpdateCartQuantityUseCase(repository: getIt<CartRepository>()),
  );
  getIt.registerLazySingleton<RemoveFromCartUseCase>(
    () => RemoveFromCartUseCase(repository: getIt<CartRepository>()),
  );
  getIt.registerFactory<CartViewModel>(
    () => CartViewModel(
      getCartUseCase: getIt<GetCartUseCase>(),
      updateCartQuantityUseCase: getIt<UpdateCartQuantityUseCase>(),
      removeFromCartUseCase: getIt<RemoveFromCartUseCase>(),
    ),
  );
  // ════════════════ FIN CART ════════════════

  // ════════════════ 🔌 COMMENTS (GET público, POST con token) ═══════════════
  getIt.registerLazySingleton<CommentApi>(
    () => CommentApi(authorizedHttp: getIt<AuthorizedHttp>()),
  );
  getIt.registerLazySingleton<CommentRepository>(
    () => CommentRepositoryImpl(api: getIt<CommentApi>()),
  );
  getIt.registerLazySingleton<GetCommentsUseCase>(
    () => GetCommentsUseCase(repository: getIt<CommentRepository>()),
  );
  getIt.registerLazySingleton<AddCommentUseCase>(
    () => AddCommentUseCase(repository: getIt<CommentRepository>()),
  );
  getIt.registerFactory<CommentsViewModel>(
    () => CommentsViewModel(
      getCommentsUseCase: getIt<GetCommentsUseCase>(),
      addCommentUseCase: getIt<AddCommentUseCase>(),
    ),
  );
  // ════════════════ FIN COMMENTS ════════════════

  // ════════════════ CONEXIONES ENTRE FEATURES ════════════════
  // Si quitas una feature, borra solo su línea 🔌: el botón desaparece solo.
  // Punto único donde se enlazan acciones de otras features hacia `items`
  // mediante callbacks, evitando imports cruzados directos.
  getIt.registerFactory<HomeViewModel>(
    () => HomeViewModel(
      getItemsUseCase: getIt<GetItemsUseCase>(),
      getCategoriesUseCase: getIt<GetCategoriesUseCase>(),
      // 🔌 FAVORITES: acción de favoritos remotos en tarjetas.
      loadFavoriteIds: () async => {
        for (final item in await getIt<GetFavoritesUseCase>().execute())
          item.id,
      },
      setFavorite: getIt<SetFavoriteUseCase>().execute,
      // 🔌 SAVED: acción de guardados locales en tarjetas.
      loadSavedIds: () async => {
        for (final item in await getIt<GetSavedItemsUseCase>().execute())
          item.id,
      },
      setSaved: getIt<SetSavedUseCase>().execute,
    ),
  );
  getIt.registerFactory<ItemDetailViewModel>(
    () => ItemDetailViewModel(
      getItemByIdUseCase: getIt<GetItemByIdUseCase>(),
      // 🔌 FAVORITES
      isFavorite: getIt<IsFavoriteUseCase>().execute,
      setFavorite: getIt<SetFavoriteUseCase>().execute,
      // 🔌 SAVED
      isSaved: getIt<IsSavedUseCase>().execute,
      setSaved: getIt<SetSavedUseCase>().execute,
      // 🔌 CART
      addToCartAction: getIt<AddToCartUseCase>().execute,
    ),
  );
}
