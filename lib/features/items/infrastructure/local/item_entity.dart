import 'dart:convert';

import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/domain/item_details.dart';

/// Fila de SQLite para un Item (como HeroEntity en superhero).
///
/// SQLite solo guarda INTEGER / REAL / TEXT, así que:
///   - Las listas de String se guardan como TEXT con jsonEncode.
///   - La subclase `details` se APLANA en columnas `detailsXxx`.
///
/// La usan las tablas `items` (caché de búsqueda) y `saved_items`
/// (tab Guardados): ambas tienen las mismas columnas.
class ItemEntity {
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

  // SUBCLASE aplanada: un campo por cada campo de ItemDetails.
  final String detailsAuthor;
  final int detailsYear;
  final List<String> detailsContributors;

  // 💡 SIN SUBCLASE: sin prefijo `details`:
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
    required this.detailsAuthor,
    required this.detailsYear,
    required this.detailsContributors,
  });

  /// Item (dominio) → fila. Aquí se aplana la subclase.
  factory ItemEntity.fromDomain(Item item) {
    return ItemEntity(
      id: item.id,
      title: item.title,
      subtitle: item.subtitle,
      category: item.category,
      price: item.price,
      stock: item.stock,
      rating: item.rating,
      image: item.image,
      description: item.description,
      tags: item.tags,
      images: item.images, // 💡 SOLO IMAGE: borra esta línea.
      highlights: item.highlights,
      detailsAuthor: item.details.author,
      detailsYear: item.details.year,
      detailsContributors: item.details.contributors,
      // 💡 SIN SUBCLASE:
      // author: item.author,
      // year: item.year,
      // contributors: item.contributors,
    );
  }

  /// Fila → Item (dominio). Aquí se vuelve a armar la subclase.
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
    details: ItemDetails(
      author: detailsAuthor,
      year: detailsYear,
      contributors: detailsContributors,
    ),
    // 💡 SIN SUBCLASE:
    // author: author,
    // year: year,
    // contributors: contributors,
  );

  /// Las claves son los NOMBRES DE COLUMNA de la tabla (app_database.dart).
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'category': category,
    'price': price,
    'stock': stock,
    'rating': rating,
    'image': image,
    'description': description,
    'tags': jsonEncode(tags), // Lista → TEXT '["new","gift"]'
    'images': jsonEncode(images), // 💡 SOLO IMAGE: borra esta línea.
    'highlights': jsonEncode(highlights),
    'detailsAuthor': detailsAuthor,
    'detailsYear': detailsYear,
    'detailsContributors': jsonEncode(detailsContributors),
    // 💡 SIN SUBCLASE:
    // 'author': author,
    // 'year': year,
    // 'contributors': jsonEncode(contributors),
  };

  factory ItemEntity.fromMap(Map<String, dynamic> map) {
    return ItemEntity(
      id: map['id'] as int,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String,
      category: map['category'] as String,
      price: (map['price'] as num).toDouble(),
      stock: map['stock'] as int,
      rating: (map['rating'] as num).toDouble(),
      image: map['image'] as String,
      description: map['description'] as String,
      tags: _decodeList(map['tags']), // TEXT → Lista
      images: _decodeList(map['images']), // 💡 SOLO IMAGE: borra esta línea.
      highlights: _decodeList(map['highlights']),
      detailsAuthor: map['detailsAuthor'] as String,
      detailsYear: map['detailsYear'] as int,
      detailsContributors: _decodeList(map['detailsContributors']),
      // 💡 SIN SUBCLASE:
      // author: map['author'] as String,
      // year: map['year'] as int,
      // contributors: _decodeList(map['contributors']),
    );
  }

  static List<String> _decodeList(Object? text) =>
      List<String>.from(jsonDecode(text as String? ?? '[]'));
}
