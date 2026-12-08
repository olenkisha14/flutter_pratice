import 'dart:convert';
import 'dart:io';

import 'package:flutter_practice/core/authorized_http.dart';
import 'package:flutter_practice/features/cart/infrastructure/remote/cart_item_dto.dart';
import 'package:flutter_practice/features/cart/infrastructure/remote/update_cart_request_dto.dart';

/// Endpoints PROTEGIDOS del carrito. AuthorizedHttp agrega el token y
/// maneja el 401 (borra la sesión y manda al login).
class CartApi {
  final AuthorizedHttp http;

  // ⚠️ CAMBIA: URL completa del recurso (sin "/" final).
  //   - Emulador Android: 10.0.2.2 apunta al localhost de tu PC.
  //   - Web / Escritorio / Simulador iOS: http://localhost:8003
  static const _baseUrl = 'http://10.0.2.2:8003/api/cart';

  const new({required this.http});

  Future<List<CartItemDto>> getCart() async {
    final response = await http.get(_baseUrl);

    if (response.statusCode == HttpStatus.ok) {
      // 📡 La lista viene en "results". Si viniera en "items", cámbialo aquí.
      final json = jsonDecode(response.body);
      final List jsons = json['results'];
      return jsons.map((e) => CartItemDto.fromJson(e)).toList();
    }
    throw Exception('No se pudo cargar el carrito');
  }

  Future<void> updateItem(UpdateCartRequestDto request) async {
    final response = await http.post(_baseUrl, request.toJson());

    if (response.statusCode == HttpStatus.ok ||
        response.statusCode == HttpStatus.created) {
      return;
    }
    // 📡 400 = sin stock suficiente (en este API).
    if (response.statusCode == HttpStatus.badRequest) {
      throw Exception('No hay stock suficiente');
    }
    throw Exception('No se pudo actualizar el carrito');
  }
}
