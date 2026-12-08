import 'package:flutter_practice/features/items/domain/item.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ACCIONES DE OTRAS FEATURES (inyectadas desde core/di)
//
// Las pantallas de items (Home y Detail) NO importan nada de `favorites/`,
// `saved/` ni `cart/`. En su lugar reciben funciones con estas firmas. En el
// DI se pasan los casos de uso así:
//     setFavorite: getIt<SetFavoriteUseCase>().execute,
//
// Si borras una feature, no pases su acción (queda null) y el botón
// correspondiente desaparece solo. Items sigue compilando.
// ─────────────────────────────────────────────────────────────────────────────

/// Ids marcados (para pintar ❤️/🔖 en TODA una lista con una sola consulta).
typedef LoadIdsAction = Future<Set<int>> Function();

/// 🔌 FAVORITES → ¿este item es favorito?
typedef IsFavoriteAction = Future<bool> Function(int itemId);

/// 🔌 FAVORITES → marca (true) o desmarca (false) el item como favorito.
typedef SetFavoriteAction = Future<void> Function(int itemId, bool isFavorite);

/// 🔌 SAVED → ¿este item está guardado en sqflite?
typedef IsSavedAction = Future<bool> Function(int itemId);

/// 🔌 SAVED → guarda (true) o quita (false). Recibe el Item completo porque
/// se guarda una copia local.
typedef SetSavedAction = Future<void> Function(Item item, bool saved);

/// 🔌 CART → agrega `quantity` unidades del item al carrito.
typedef AddToCartAction = Future<void> Function(int itemId, int quantity);
