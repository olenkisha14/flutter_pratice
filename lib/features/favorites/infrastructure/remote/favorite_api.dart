import 'dart:convert';
import 'dart:io';

import 'package:flutter_practice/core/authorized_http.dart';
import 'package:flutter_practice/features/favorites/infrastructure/remote/favorite_update_request_dto.dart';
import 'package:flutter_practice/features/items/infrastructure/remote/item_dto.dart';

/// Endpoints PROTEGIDOS de favoritos. AuthorizedHttp agrega el token y
/// maneja el 401 (manda al login).
class FavoriteApi {
  final AuthorizedHttp http;

  // ⚠️ CAMBIA: URL completa del recurso (sin "/" final).
  //   - Emulador Android: 10.0.2.2 apunta al localhost de tu PC.
  //   - Web / Escritorio / Simulador iOS: http://localhost:8003
  static const _baseUrl = 'http://10.0.2.2:8003/api/favorites';

  const new({required this.http});

  Future<List<ItemDto>> getFavorites() async {
    final response = await http.get(_baseUrl);

    if (response.statusCode == HttpStatus.ok) {
      // 📡 { "count", "results": [ ...items... ] } → mismos campos que /api/items,
      // por eso se reutiliza ItemDto (dependencia intencional con items).
      final json = jsonDecode(response.body);
      final List jsons = json['results'];
      return jsons.map((e) => ItemDto.fromJson(e)).toList();
    }
    throw Exception('No se pudieron cargar los favoritos');
  }

  Future<void> setFavorite(FavoriteUpdateRequestDto request) async {
    final response = await http.post(_baseUrl, request.toJson());

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception('No se pudo actualizar el favorito');
    }
  }
}
