/// "Subclase" del item: un objeto ANIDADO dentro de Item (composición).
/// Es como `PowerStats` dentro de `Hero` en el proyecto superhero.
///
/// 📡 Viene del JSON anidado:
///   "details": { "author": "...", "year": 2024, "contributors": ["...", "..."] }
///
/// ⚠️ CAMBIA: renombra la clase y sus campos según el enunciado. Ejemplos:
///   - Receta:   RecipeInfo { chef, minutes, ingredients }
///   - Película: MovieInfo  { director, year, cast }
///   - Héroe:    PowerStats { intelligence, strength, ... } (todo int)
///
/// 💡 SIN SUBCLASE: si el JSON viene plano ("author", "year", "contributors"
/// sueltos en el item), borra este archivo y pon los campos directamente en
/// Item (ver los comentarios 💡 SIN SUBCLASE en item.dart).
class ItemDetails {
  final String author;
  final int year;

  /// Lista de String DENTRO del objeto anidado (colaboradores, créditos...).
  /// Se muestra como lista por puntos en el detalle. Puede ser [].
  final List<String> contributors;

  const new({this.author = '', this.year = 0, this.contributors = const []});

  /// Valor por defecto cuando el JSON no trae "details" (o viene null).
  static const empty = ItemDetails();
}
