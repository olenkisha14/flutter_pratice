import 'package:flutter_practice/features/items/domain/item_details.dart';

/// DTO del objeto ANIDADO "details" (como PowerStatsDto en superhero).
/// 📡 JSON:
///   "details": { "author": "SoundWave Labs", "year": 2024,
///                "contributors": ["Ana Ruiz", "Luis Paz"] }
///
/// 💡 SIN SUBCLASE: si el JSON no trae "details" sino los campos sueltos,
/// borra este archivo y lee esos campos directo en ItemDto.fromJson.
class ItemDetailsDto {
  final String author;
  final int year;
  final List<String> contributors;

  const new({
    required this.author,
    required this.year,
    required this.contributors,
  });

  factory ItemDetailsDto.fromJson(Map<String, dynamic> json) {
    return ItemDetailsDto(
      author: json['author'] ?? '', // 📡 otro nombre? p. ej. json['director']
      // 📡 Si el número viene como TEXTO ("2024"), como en superhero
      // ("intelligence": "100"), usa: int.tryParse('${json['year']}') ?? 0
      year: json['year'] ?? 0,
      // 📡 LISTA DE STRING dentro del objeto anidado.
      contributors: List<String>.from(json['contributors'] ?? []),
    );
  }

  ItemDetails toDomain() =>
      ItemDetails(author: author, year: year, contributors: contributors);
}
