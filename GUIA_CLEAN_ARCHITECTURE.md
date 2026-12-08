# Guía universal: proyecto Flutter con Clean Architecture (4 capas)

Guía paso a paso para crear desde cero un proyecto con la misma arquitectura que Easy Recipe: **feature-first + 4 capas** (`domain`, `application`, `infrastructure`, `presentation`) e inyección de dependencias con `get_it`.

Sirve para cualquier app: solo cambia el nombre de la feature y sus datos. Como ejemplo genérico se usa una feature **`product`** (listar productos desde una API y marcarlos como favoritos en SQLite).

---

## Parte A — Preparar el proyecto (una sola vez)

### Paso 1. Crear el proyecto
```bash
flutter create mi_app
cd mi_app
```

### Paso 2. Agregar dependencias
```bash
flutter pub add http get_it sqflite path flutter_bloc
```
| Paquete | Para qué |
|---|---|
| `http` | Consumir APIs REST |
| `sqflite` + `path` | Base de datos local |
| `get_it` | Inyección de dependencias |
| `flutter_bloc` | Manejo de estado con Cubit (opcional si usas `ChangeNotifier`) |

### Paso 3. Crear la estructura base
```
lib/
├── main.dart
├── core/
│   ├── app_database.dart        # solo si usas SQLite
│   └── di/
│       └── dependency_injection.dart
└── features/
```

### Paso 4. Configurar la base de datos (si aplica) — `core/app_database.dart`
```dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final path = join(await getDatabasesPath(), 'mi_app_db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('create table favorites (id integer primary key)');
      },
    );
  }
}
```

### Paso 5. Crear el archivo de inyección — `core/di/dependency_injection.dart`
```dart
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // Se irá llenando en el paso 13 de cada feature
}
```

### Paso 6. Llamar a la inyección en `main.dart`
```dart
void main() {
  setupDependencies();          // SIEMPRE antes de runApp
  runApp(const MainApp());
}
```

---

## Parte B — Crear una feature (repetir por cada feature)

### Paso 7. Crear las carpetas de la feature
```
lib/features/product/
├── domain/
├── application/
├── infrastructure/
│   ├── local/      # sqflite: *_dao.dart (si hay BD local)
│   ├── remote/     # API: *_api.dart, *_dto.dart (si hay API)
│   └── product_repository_impl.dart
└── presentation/
```

> **Orden recomendado:** de adentro hacia afuera → `domain` → `infrastructure` → `application` → `presentation` → DI. Así cada archivo nuevo solo depende de cosas que ya existen.

---

### CAPA 1 — DOMAIN (el núcleo, Dart puro)

### Paso 8. Entidad — `domain/product.dart`
Representa el dato **como lo necesita la app**, no como lo manda el backend.
```dart
class Product {
  final int id;
  final String title;
  final double price;

  const Product({required this.id, required this.title, required this.price});
}
```

### Paso 9. Contrato del repositorio — `domain/product_repository.dart`
Define **qué** se puede hacer, no **cómo**.
```dart
import 'package:mi_app/features/product/domain/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts();
}
```
✅ Checklist: sin imports de `flutter`, `http`, `sqflite` ni `fromJson`.

---

### CAPA 2 — INFRASTRUCTURE (de dónde vienen los datos)

### Paso 10a. DTO — `infrastructure/remote/product_dto.dart`
Copia **exacta** del JSON del backend.
```dart
class ProductDto {
  final int id;
  final String name;     // el backend lo llama "name"
  final num price;

  const ProductDto({required this.id, required this.name, required this.price});

  factory ProductDto.fromJson(Map<String, dynamic> json) {
    return ProductDto(id: json['id'], name: json['name'], price: json['price']);
  }

  // Si el DTO se ENVÍA al backend, agrega toJson():
  // Map<String, dynamic> toJson() => {'id': id, 'name': name, 'price': price};
}
```

### Paso 10b. API — `infrastructure/remote/product_api.dart`
Hace la petición HTTP y devuelve DTOs.
```dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:mi_app/features/product/infrastructure/remote/product_dto.dart';

class ProductApi {
  final String url = 'https://mi-backend.com/api/products';

  Future<List<ProductDto>> getProducts() async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == HttpStatus.ok) {
      final List jsons = jsonDecode(response.body)['results'];
      return jsons.map((e) => ProductDto.fromJson(e)).toList();
    }
    throw Exception('Failed to load products');
  }
}
```
Para un **POST** (ej. login): `http.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode(requestDto.toJson()))`.

### Paso 10c. DAO (solo si hay datos locales) — `infrastructure/local/favorite_dao.dart`
```dart
import 'package:mi_app/core/app_database.dart';

class FavoriteDao {
  final AppDatabase appDatabase;
  const FavoriteDao({required this.appDatabase});

  Future<List<int>> getFavorites() async {
    final db = await appDatabase.database;
    final List maps = await db.query('favorites');
    return maps.map((m) => m['id'] as int).toList();
  }

  Future<void> addFavorite(int id) async =>
      (await appDatabase.database).insert('favorites', {'id': id});

  Future<void> removeFavorite(int id) async =>
      (await appDatabase.database).delete('favorites', where: 'id = ?', whereArgs: [id]);
}
```

### Paso 11. Implementación del repositorio — `infrastructure/product_repository_impl.dart`
Cumple el contrato del dominio y **convierte DTO → Entidad**.
```dart
import 'package:mi_app/features/product/domain/product.dart';
import 'package:mi_app/features/product/domain/product_repository.dart';
import 'package:mi_app/features/product/infrastructure/remote/product_api.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductApi api;
  const ProductRepositoryImpl({required this.api});

  @override
  Future<List<Product>> getProducts() async {
    final dtos = await api.getProducts();
    return dtos
        .map((e) => Product(id: e.id, title: e.name, price: e.price.toDouble()))
        .toList();
  }
}
```

---

### CAPA 3 — APPLICATION (casos de uso)

### Paso 12. Un caso de uso por acción — `application/get_products_use_case.dart`
```dart
import 'package:mi_app/features/product/domain/product.dart';
import 'package:mi_app/features/product/domain/product_repository.dart';

class GetProductsUseCase {
  final ProductRepository repository;   // el CONTRATO, no el Impl
  const GetProductsUseCase({required this.repository});

  Future<List<Product>> execute() => repository.getProducts();
}
```
Si hay reglas de negocio, van aquí. Ejemplo (toggle de favorito):
```dart
Future<void> execute(int id) async {
  final ids = await repository.getFavorites();
  ids.contains(id) ? await repository.removeFavorite(id) : await repository.addFavorite(id);
}
```

---

### CAPA 4 — PRESENTATION (UI y estado)

Elige **una** de las dos opciones.

#### Opción A: Cubit + estados (recomendada para flujos con carga/éxito/error)

**Paso 13a. Estados** — `presentation/product_state.dart`
```dart
import 'package:mi_app/features/product/domain/product.dart';

sealed class ProductState { const ProductState(); }

class ProductInitial extends ProductState { const ProductInitial(); }
class ProductLoading extends ProductState { const ProductLoading(); }
class ProductSuccess extends ProductState {
  final List<Product> products;
  const ProductSuccess({required this.products});
}
class ProductFailure extends ProductState {
  final String message;
  const ProductFailure({required this.message});
}
```

**Paso 14a. ViewModel** — `presentation/product_view_model.dart`
```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mi_app/features/product/application/get_products_use_case.dart';
import 'package:mi_app/features/product/presentation/product_state.dart';

class ProductViewModel extends Cubit<ProductState> {
  final GetProductsUseCase getProducts;
  ProductViewModel({required this.getProducts}) : super(const ProductInitial());

  Future<void> load() async {
    emit(const ProductLoading());
    try {
      emit(ProductSuccess(products: await getProducts.execute()));
    } catch (e) {
      emit(ProductFailure(message: e.toString()));
    }
  }
}
```

**Paso 15a. Página** — `presentation/product_page.dart`
```dart
BlocProvider(
  create: (_) => getIt<ProductViewModel>()..load(),
  child: BlocBuilder<ProductViewModel, ProductState>(
    builder: (context, state) => switch (state) {
      ProductInitial() || ProductLoading() => const Center(child: CircularProgressIndicator()),
      ProductFailure(:final message)      => Center(child: Text(message)),
      ProductSuccess(:final products)     => ListView(
          children: products.map((p) => ListTile(title: Text(p.title))).toList(),
        ),
    },
  ),
);
```
Usa `BlocConsumer` cuando además necesites efectos (navegar, mostrar `SnackBar`) en el `listener`.

#### Opción B: ChangeNotifier (simple, compartible entre pantallas)

```dart
class ProductViewModel extends ChangeNotifier {
  final GetProductsUseCase getProducts;
  ProductViewModel({required this.getProducts});

  bool isLoading = false;
  List<Product> products = [];

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    products = await getProducts.execute();
    isLoading = false;
    notifyListeners();
  }
}
```
En la página: recibir el ViewModel por constructor y usar `ListenableBuilder(listenable: viewModel, builder: ...)`, llamando `viewModel.load()` en `initState`.

---

### Paso 16. Registrar la feature en la inyección de dependencias
En `core/di/dependency_injection.dart`, **en orden de abajo hacia arriba**:
```dart
void setupDependencies() {
  // core
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // product
  getIt.registerLazySingleton<ProductApi>(() => ProductApi());
  getIt.registerLazySingleton<ProductRepository>(          // tipo = CONTRATO
    () => ProductRepositoryImpl(api: getIt<ProductApi>()),
  );
  getIt.registerLazySingleton<GetProductsUseCase>(
    () => GetProductsUseCase(repository: getIt<ProductRepository>()),
  );
  getIt.registerFactory<ProductViewModel>(                 // ver nota
    () => ProductViewModel(getProducts: getIt<GetProductsUseCase>()),
  );
}
```
> **Nota:** usa `registerLazySingleton` para el ViewModel si quieres que su estado se comparta entre pantallas (como `HomeViewModel` en Home y Favorites). Usa `registerFactory` si cada pantalla debe empezar con un estado limpio — importante con Cubits, porque un Cubit cerrado por `BlocProvider` no puede reutilizarse.

### Paso 17. Conectar la pantalla a la navegación
Agrega la página a tu `MainPage` / `NavigationBar` o navega con `Navigator.push(...)`.

### Paso 18. Probar
```bash
flutter analyze
flutter run
```

---

## Resumen: checklist por feature

| # | Capa | Archivo | ¿Obligatorio? |
|---|---|---|---|
| 1 | domain | `<entidad>.dart` | Sí |
| 2 | domain | `<feature>_repository.dart` (abstract) | Sí |
| 3 | infrastructure/remote | `<entidad>_dto.dart` | Si hay API |
| 4 | infrastructure/remote | `<feature>_api.dart` | Si hay API |
| 5 | infrastructure/local | `<feature>_dao.dart` + tabla en `AppDatabase` | Si hay BD local |
| 6 | infrastructure (raíz) | `<feature>_repository_impl.dart` | Sí |
| 7 | application | `<accion>_use_case.dart` (uno por acción) | Sí |
| 8 | presentation | `<feature>_state.dart` | Solo con Cubit |
| 9 | presentation | `<feature>_view_model.dart` | Sí |
| 10 | presentation | `<feature>_page.dart` + widgets | Sí |
| 11 | core/di | Registrar API/DAO → Repo → UseCase → VM | Sí |

## Reglas de oro

1. **`domain` no importa nada** externo (ni Flutter, ni http, ni sqflite).
2. **El JSON solo existe en `infrastructure`.** Fuera de ahí, todo es entidad.
3. **El repositorio se registra con el tipo del contrato** (`registerLazySingleton<ProductRepository>`), así se puede cambiar la implementación sin tocar nada más.
4. **El ViewModel solo habla con casos de uso**, nunca con APIs o DAOs.
5. **Todo se inyecta por constructor**; solo la capa de DI (y el punto donde se crea la página) llama a `getIt`.
6. **Un caso de uso = una acción** del usuario, con un único método `execute`.

## Errores comunes

| Síntoma | Causa |
|---|---|
| `GetIt: Object/factory with type X is not registered` | Falta registrarlo, o se pidió `getIt<XImpl>()` en vez de `getIt<X>()`. |
| `Bad state: Cannot emit new states after calling close` | Cubit registrado como singleton y cerrado por `BlocProvider`. Usa `registerFactory`. |
| `type 'int' is not a subtype of type 'double'` | Números del JSON: castear con `(json['x'] as num).toDouble()`. |
| La UI no se actualiza | Falta `notifyListeners()` / `emit(...)`, o la página no escucha (`ListenableBuilder` / `BlocBuilder`). |
| `databaseFactory not initialized` | `sqflite` no funciona en web/desktop sin `sqflite_common_ffi`. |
