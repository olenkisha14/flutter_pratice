import 'dart:convert';
import 'dart:io';

import 'package:flutter_practice/features/items/infrastructure/remote/item_dto.dart';
import 'package:http/http.dart' as http;

/// Servicio REST público para consultar el catálogo de ítems (sin token).
class ItemApi {
  // ⚠️ CAMBIA: URL completa del recurso (sin "/" final).
  //   - Emulador Android: 10.0.2.2 apunta al localhost de tu PC.
  //   - Web / Escritorio / Simulador iOS: http://localhost:8003
  static const _baseUrl = 'http://10.0.2.2:8003/api/items';

  /// Consulta ítems con filtros opcionales por categoría o término (`GET /api/items`).
  Future<List<ItemDto>> getItems({String? category, String? query}) async {
    // ⚠️ CAMBIA: nombre de los query params (?category= / ?q= / ?search=).
    final params = <String, String>{
      if (category != null && category.isNotEmpty) 'category': category,
      if (query != null && query.isNotEmpty) 'q': query,
    };
    final response = await http.get(
      Uri.parse(_baseUrl).replace(
        queryParameters: params.isEmpty ? null : params,
      ),
    );

    if (response.statusCode == HttpStatus.ok) {
      // 📡 Aquí la lista viene en { "count", "results": [...] }.
      // Si el backend devuelve un array directo `[...]`, usa:
      //   final List jsons = jsonDecode(response.body);
      final json = jsonDecode(response.body);
      final List jsons = json['results'];
      return jsons.map((e) => ItemDto.fromJson(e)).toList();
    }
    throw Exception('No se pudieron cargar los productos');
  }

  /// Búsqueda por texto (`GET /api/items/search/{query}`), estilo Superhero API:
  /// 📡 { "response": "success" | "error", "results-for": "lamp",
  ///      "results": [ ...items... ] }
  Future<List<ItemDto>> searchItems(String query) async {
    // ⚠️ CAMBIA: ruta de búsqueda. Si tu API busca con query param, usa
    // getItems(query: query). `encodeComponent` escapa espacios y tildes.
    final response = await http.get(
      Uri.parse('$_baseUrl/search/${Uri.encodeComponent(query)}'),
    );

    if (response.statusCode == HttpStatus.ok) {
      final json = jsonDecode(response.body);
      // 📡 Algunos APIs devuelven HTTP 200 con `response: "error"` y SIN "results"
      // cuando no hay coincidencias → se trata como lista vacía.
      if (json['response'] == 'error') return [];
      final List jsons = json['results'] ?? [];
      return jsons.map((e) => ItemDto.fromJson(e)).toList();
    }
    throw Exception('Error al realizar la búsqueda');
  }

  /// Obtiene el detalle de un ítem por su identificador (`GET /api/items/{id}`).
  Future<ItemDto> getItemById(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/$id'));

    if (response.statusCode == HttpStatus.ok) {
      return ItemDto.fromJson(jsonDecode(response.body));
    }
    throw Exception('Producto no encontrado');
  }

  /// Obtiene la lista de categorías disponibles (`GET /api/items/categories`).
  Future<List<String>> getCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories'));

    if (response.statusCode == HttpStatus.ok) {
      // 📡 { "count": 4, "results": ["electronics", ...] } → lista de String.
      final json = jsonDecode(response.body);
      return List<String>.from(json['results'] ?? []);
    }
    throw Exception('No se pudieron obtener las categorías');
  }
}
