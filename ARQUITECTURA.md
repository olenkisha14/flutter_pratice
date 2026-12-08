# Arquitectura del proyecto — Template (items genéricos)

Plantilla para adaptar a cualquier caso parecido (libros, canciones, productos...).
Usa **Clean Architecture organizada por features** (*feature-first*): cada feature
tiene 4 capas y se puede **quitar** sin romper las demás. El backend es la
**Template API** (`api-practice`, rama `feature/template-api`, carpeta `template/`).

## Leyenda de comentarios

Busca estas marcas en el proyecto (Ctrl+Shift+F) para saber qué tocar:

| Marca | Significa | Dónde aparece |
|---|---|---|
| `⚠️ CAMBIA:` | Depende del enunciado o de la app | Textos, URL base, rutas, nombre de BD, tablas, campos de la entidad |
| `📡 JSON:` | Depende de la **forma del JSON** del API | Cada campo de cada DTO, el `jsonDecode` de cada API, códigos de estado |
| `🔌 NOMBRE` | **Desacoplable**: borrar esto para quitar esa feature | Bloques del DI, tabs, imports, acciones del detalle, callbacks opcionales |
| `✅ FIJO` | Patrón que no se toca | Apertura de BD, sesión, navegación |
| `💡 SIN SUBCLASE` | Cómo sería si el JSON viene **plano** (sin objeto `details`) | Item, DTO, ItemEntity, tabla, detalle |
| `💡 SOLO IMAGE` | Cómo sería si el item tiene **una sola imagen** (sin lista `images`) | Item, DTO, ItemEntity, tabla, galería del detalle |

- **API nueva** → busca `📡` y `⚠️ CAMBIA` (empieza por el `_baseUrl` de cada `*_api.dart`).
- **Quitar una feature** → busca `🔌 NOMBRE` (p. ej. `🔌 CART`) y borra cada bloque.

## Stack

| Necesidad | Paquete |
|---|---|
| HTTP / API REST | `http` |
| Base de datos local (historial de búsqueda) | `sqflite` + `path` |
| Sesión persistente (token + usuario) | `shared_preferences` |
| Inyección de dependencias | `get_it` |
| Manejo de estado | `flutter_bloc` (Cubit) |

## Flujo de la app

```
Onboarding (siempre) ──[Comenzar]──▶ SessionGate ──┬─ hay sesión ─▶ MainPage (tabs)
                                                    └─ no hay ────▶ LoginPage ⇄ RegisterPage
MainPage: Home · Search · Favorites · Guardados · Cart  ──[tap item]──▶ ItemDetailPage (+ comentarios)
Logout o respuesta 401 en cualquier endpoint 🔒 ──▶ LoginPage
```

Toda la navegación está en `lib/app/app_routes.dart`: las features no se conocen
entre sí, avisan con callbacks (`onStart`, `onLoginSuccess`, `onRegisterTap`, `onLogout`).

Home y Detail muestran ❤️ (favorites), 🔖 (saved) y "Add to cart" (cart) sin importar
esas features: reciben **acciones** (funciones) cuyas firmas están en
`features/items/presentation/item_actions.dart`. El DI las conecta en la sección
CONEXIONES; si no pasas una acción, su botón desaparece.

## Estructura de carpetas

```
lib/
├── main.dart                    # await setupDependencies() + runApp()
├── app/
│   └── app_routes.dart          # Navegación central + SessionGate
├── core/
│   ├── authorized_http.dart     # GET/POST (URL completa) con Bearer token + manejo de 401
│   ├── session_storage.dart     # Token + usuario en shared_preferences
│   ├── app_database.dart        # SQLite: search_history, items (caché), saved_items
│   ├── theme.dart
│   └── di/dependency_injection.dart
└── features/
    ├── onboarding/   presentation/ (solo UI: imagen + texto + botón)
    ├── auth/         login, 🔌 register, logout, restaurar sesión (modo A/B)
    ├── items/        feature BASE: Item (+ subclase ItemDetails), ItemCard, BulletList,
    │                 Home (lista + categorías), detalle, caché SQLite de búsqueda
    ├── search/       pantalla de búsqueda + historial en SQLite
    ├── favorites/    ❤️ favoritos por cuenta (API con token)
    ├── saved/        🔖 favoritos locales (SQLite), tab "Guardados"
    ├── cart/         carrito (API con token)
    ├── comments/     sección de comentarios del detalle (GET público, POST con token)
    └── main/         MainPage (tabs) + AppTab
```

Cada feature con datos tiene `domain/`, `application/`, `infrastructure/` y `presentation/`.

## Las 4 capas

```
 presentation  ──►  application  ──►  domain  ◄──  infrastructure
   (UI, VM)        (casos de uso)   (entidades,     (API, DAO, DTO,
                                     contratos)      repo impl)
```

- **domain**: entidades (`Item`, `User`, `Comment`) y contratos (`abstract class ...Repository`). Dart puro.
- **application**: un caso de uso por acción (`LoginUseCase`, `SearchItemsUseCase`...). Aquí van las validaciones.
- **infrastructure**: `remote/` (`*_api.dart` HTTP + `*_dto.dart` forma exacta del JSON), `local/` (`*_dao.dart` / `*_entity.dart` de SQLite) y, en la raíz, `*_repository_impl.dart` (mapea DTO → entidad). Una feature solo tiene la carpeta que usa. **Es la única capa que conoce el JSON.**
- **presentation**: páginas, widgets, `Cubit` (ViewModel) y estados.

## Si el JSON del API es distinto

Solo cambia el **DTO** (`infrastructure/`). La entidad, los casos de uso y las pantallas no se enteran.

| Cambio en el JSON | Qué ajustar |
|---|---|
| Otro nombre de campo (`first_name`, `accessToken`, `cover`) | La clave en `fromJson` |
| Anidado vs. plano (`user.firstName` vs `firstName`) | La ruta en `fromJson` |
| Lista suelta `[...]` en vez de `{ "results": [...] }` | La línea de `jsonDecode` en el `*_api.dart` |
| Otro tipo (`"price": "39.9"`, `"id": "abc"`) | `double.parse(...)` o cambiar `int` → `String` |
| Campo que a veces es `null` o no viene | Valor por defecto: `?? ''`, `?? 0`, `?? []` |
| Lista de String (`tags`, `images`, `highlights`) | `List<String>.from(json['tags'] ?? [])` |
| Objeto anidado (`"details": {...}`) | Su propio DTO: `ItemDetailsDto.fromJson(json['details'] ?? {})` |
| Número como texto (`"year": "2024"`, como superhero) | `int.tryParse('${json['year']}') ?? 0` |
| Imagen anidada (`"image": {"url": ...}`) | `json['image']?['url'] ?? ''` |
| Respuesta tipo superhero (`"response": "error"`) | Tratarla como lista vacía (ver `ItemApi.searchItems`) |

## Subclase (objeto anidado) y listas

El item trae listas de String **fuera** y **dentro** de un objeto anidado:

```json
{ "id": 1, "title": "...", "tags": ["new"], "images": ["..."],
  "highlights": ["Bluetooth 5.3", "30 h de batería"],
  "details": { "author": "SoundWave Labs", "year": 2024,
               "contributors": ["Ana Ruiz", "Luis Paz"] } }
```

- `details` → clase `ItemDetails` dentro de `Item` (como `PowerStats` dentro de `Hero`),
  con su DTO `ItemDetailsDto`. En la UI: `item.details.author`.
- `highlights` y `details.contributors` se muestran con `BulletList` (lista por puntos,
  se oculta si está vacía). Sirve para ingredientes, colaboradores, reparto...
- En SQLite las listas van como TEXT (`jsonEncode`) y la subclase se **aplana**
  (`detailsAuthor`, `detailsYear`, `detailsContributors`) en `ItemEntity`.
- Busca `💡 SIN SUBCLASE` para ver la versión plana, y `💡 SOLO IMAGE` para la
  versión con una sola imagen.

## Búsqueda estilo superhero (offline-first)

`ItemRepositoryImpl.searchItems`:
1. `GET /api/items/search/{query}` → `{ "response", "results-for", "results": [...] }`
2. Guarda cada item en la tabla `items` (sqflite, `replace`).
3. Responde **siempre** desde sqflite con `LIKE` → sin internet devuelve lo ya buscado.

El detalle también cae a la caché si el API falla. El historial de búsquedas
(`search_history`) sigue igual: se guarda al presionar Enter o tocar un resultado.

## Sesión persistente (dos modos)

Al hacer login se guardan **token + usuario** en `shared_preferences`. Al abrir la app,
`RestoreSessionUseCase` decide (se elige en el DI con `validateWithServer`):

- **Modo A (por defecto, solo login):** si hay token guardado, entra directo. Si el token venció,
  el primer endpoint 🔒 responde 401 → `AuthorizedHttp` borra la sesión y manda al login.
  Funciona aunque el API **no** tenga `/me`.
- **Modo B (con `/me`):** antes de entrar valida el token con `GET /api/users/me`.

## Cómo quitar una feature (ejemplo: comments)

1. `core/di/dependency_injection.dart`: borra el bloque `🔌 COMMENTS` y sus imports.
2. `features/main/main_page.dart`: borra la línea `commentsBuilder:` y sus imports `🔌 COMMENTS`.
3. Borra la carpeta `features/comments/`.
4. `flutter analyze` → sin errores. El detalle ya no muestra la sección.

Igual con `🔌 REGISTER`, `🔌 SEARCH`, `🔌 FAVORITES`, `🔌 SAVED`, `🔌 CART`, `🔌 ONBOARDING`.
Para `🔌 SAVED` también borra la tabla `saved_items` en `core/app_database.dart`.

## Convenciones

- **Archivos:** `snake_case.dart` con sufijo por rol: `_repository.dart`, `_repository_impl.dart`, `_use_case.dart`, `_api.dart`, `_dao.dart`, `_dto.dart`, `_view_model.dart`, `_state.dart`, `_page.dart`.
- **Imports:** absolutos con `package:flutter_practice/...`.
- **Constructores:** sintaxis de Dart 3.13 (`const new({required this.repository});`).
- **ViewModels:** `registerFactory`; la pantalla dueña los cierra en `dispose`.
- **Dependencias:** se inyectan por constructor. Solo `core/di`, `main.dart`, `app_routes.dart` y `main_page.dart` llaman a `getIt<...>()`.

## Correr contra la API local

```powershell
cd ..\api-practice\template
.venv\Scripts\Activate.ps1
uvicorn app.main:app --host 0.0.0.0 --port 8003
```

Usuario de prueba: `string` / `string`. Desde el emulador Android la PC es `10.0.2.2`
(ya configurado en el `_baseUrl` de cada `*_api.dart`).
