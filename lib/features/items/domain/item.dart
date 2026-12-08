import 'package:flutter_practice/features/items/domain/item_details.dart';

/// Modelo de dominio principal `Item`. Los nombres pertenecen a la aplicación;
/// la conversión desde JSON/SQLite ocurre en `ItemDto.toDomain()` e `ItemEntity.toDomain()`.
///
/// ⚠️ CAMBIA: adapta los campos según el dominio requerido (ej. para libros: `subtitle` = autor,
/// `tags` = géneros; para canciones: `subtitle` = artista, sin precio ni stock).
/// Si eliminas una propiedad, el analizador señalará todos los lugares a ajustar.
class Item {
  final int id; // ⚠️ Si el backend usa ids alfanuméricos ("abc123"), cambia a String.
  final String title;
  final String subtitle;
  final String category;
  final double price;
  final int stock;
  final double rating;
  final String image;
  final String description;

  /// Etiquetas cortas asociadas al ítem (ej. "nuevo", "destacado").
  final List<String> tags;

  /// URLs de la galería; si viene vacía se usa `image` como respaldo.
  // 💡 SOLO IMAGE: si el API entrega una única imagen, borra `images` y el getter
  // `gallery`; el detalle muestra un Image.network (ver item_detail_page.dart).
  final List<String> images;

  /// Puntos clave o características en el nivel raíz del ítem.
  final List<String> highlights;

  /// Objeto anidado con metadatos adicionales y su propia lista (`contributors`).
  final ItemDetails details;

  // 💡 SIN SUBCLASE: si el JSON viene plano sin objeto `details`, los campos van aquí:
  // final String author;
  // final int year;
  // final List<String> contributors;
  // (y en el constructor: this.author = '', this.year = 0, this.contributors = const [])

  const new({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    this.subtitle = '',
    this.category = '',
    this.stock = 0,
    this.rating = 0,
    this.description = '',
    this.tags = const [],
    this.images = const [],
    this.highlights = const [],
    this.details = ItemDetails.empty,
  });

  /// Garantiza que la galería siempre tenga al menos la imagen principal.
  // 💡 SOLO IMAGE: borra este getter.
  List<String> get gallery => images.isEmpty ? [image] : images;

  bool get isOutOfStock => stock <= 0;
}
