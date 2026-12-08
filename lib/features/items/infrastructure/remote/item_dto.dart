import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/infrastructure/remote/item_details_dto.dart';

/// DTO que refleja la estructura JSON recibida desde el API de ítems.
///
/// 📡 JSON:
///   { "id": 1, "title": "...", "subtitle": "...", "category": "books",
///     "price": 39.9, "stock": 12, "rating": 4.8, "image": "https://...",
///     "description": "...", "tags": ["new"], "images": ["https://..."],
///     "highlights": ["...", "..."],
///     "details": { "author": "...", "year": 2020, "contributors": ["..."] } }
///
/// También es reutilizado por `favorites` (ya que GET /api/favorites retorna ítems),
/// por lo cual la conversión `toDomain()` reside directamente en este DTO.
class ItemDto {
  final int id;
  final String title;
  final String subtitle;
  final String category;
  final double price;
  final int stock;
  final double rating;
  final String image;
  final String description;
  final List<String> tags;
  final List<String> images; // 💡 SOLO IMAGE: borra este campo.
  final List<String> highlights;

  /// DTO para el subobjeto anidado `details`.
  final ItemDetailsDto details;

  // 💡 SIN SUBCLASE: en vez de `details`, campos sueltos:
  // final String author;
  // final int year;
  // final List<String> contributors;

  const new({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.price,
    required this.stock,
    required this.rating,
    required this.image,
    required this.description,
    required this.tags,
    required this.images,
    required this.highlights,
    required this.details,
  });

  factory ItemDto.fromJson(Map<String, dynamic> json) {
    return ItemDto(
      id: json['id'], // 📡 Si llega como String ("12") → int.parse(json['id']).
      title: json['title'] ?? '', // 📡 ¿Otra clave? p. ej. json['name'].
      subtitle: json['subtitle'] ?? '', // 📡 p. ej. json['author'] / json['artist']
      category: json['category'] ?? '',
      // 📡 Casteo vía `num` para soportar tanto enteros (39) como decimales (39.9).
      // Con `as double`, un entero rompe la app. Si viene como texto → double.parse.
      price: (json['price'] as num? ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      rating: (json['rating'] as num? ?? 0).toDouble(),
      // 📡 ¿Otra clave? p. ej. json['cover'] / json['thumbnail'].
      // 📡 Si la imagen viene anidada (ej. {"image": {"url": "..."}}), usar json['image']?['url'] ?? ''.
      image: json['image'] ?? '',
      description: json['description'] ?? '',
      // 📡 LISTA DE STRING: List<String>.from(...) convierte el List<dynamic>
      // del JSON. `?? []` → si no viene o es null, queda lista vacía.
      tags: List<String>.from(json['tags'] ?? []),
      // 💡 SOLO IMAGE: borra esta línea (solo queda `image` de arriba).
      images: List<String>.from(json['images'] ?? []),
      // 📡 Si la lista viene de OBJETOS: [{"url": "..."}, ...] →
      //   images: (json['images'] as List? ?? []).map((e) => e['url'] as String).toList(),
      highlights: List<String>.from(json['highlights'] ?? []),
      // 📡 SUBCLASE: parsea el subobjeto `details` con su propio DTO. `?? {}` →
      // si no viene, queda con valores por defecto en vez de romper.
      details: ItemDetailsDto.fromJson(json['details'] ?? {}),
      // 💡 SIN SUBCLASE (JSON plano: "author", "year", "contributors"):
      // author: json['author'] ?? '',
      // year: json['year'] ?? 0,
      // contributors: List<String>.from(json['contributors'] ?? []),
    );
  }

  /// Convierte el DTO remoto a la entidad de dominio `Item`.
  Item toDomain() => Item(
    id: id,
    title: title,
    subtitle: subtitle,
    category: category,
    price: price,
    stock: stock,
    rating: rating,
    image: image,
    description: description,
    tags: tags,
    images: images, // 💡 SOLO IMAGE: borra esta línea.
    highlights: highlights,
    details: details.toDomain(),
    // 💡 SIN SUBCLASE:
    // author: author,
    // year: year,
    // contributors: contributors,
  );
}
