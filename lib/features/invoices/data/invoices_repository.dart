import '../../../core/models/pagina_catalogo.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_controller.dart';
import '../domain/factura.dart';

class InvoicesRepository {
  InvoicesRepository(this._auth);

  final AuthController _auth;

  Future<PaginaCatalogo<Factura>> listar({
    required String query,
    required int pagina,
    required int porPagina,
  }) async {
    final data = await _auth.authenticatedRequest(
      'GET',
      '/facturas',
      queryParameters: {
        'pagina': pagina,
        'por_pagina': porPagina,
      },
    );

    if (data['ok'] != true) {
      throw const ApiException(
        'La respuesta del servidor no indicó éxito.',
      );
    }

    final rawFacturas = data['facturas'];
    if (rawFacturas is! List<dynamic>) {
      throw const ApiException(
        'La respuesta del servidor no incluye la lista de facturas o tiene un formato inválido.',
      );
    }

    final total = data['total'];
    if (total is! num) {
      throw const ApiException(
        'La respuesta del servidor no incluye un total válido.',
      );
    }

    final paginaResp = data['pagina'];
    if (paginaResp is! num) {
      throw const ApiException(
        'La respuesta del servidor no incluye una página válida.',
      );
    }

    final items = rawFacturas
        .whereType<Map<String, dynamic>>()
        .map(Factura.fromJson)
        .toList(growable: false);

    return PaginaCatalogo(
      items: items,
      total: total.toInt(),
      pagina: paginaResp.toInt(),
      porPagina: porPagina,
    );
  }
}
