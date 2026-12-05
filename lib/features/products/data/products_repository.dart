import '../../../core/models/pagina_catalogo.dart';
import '../../auth/data/auth_controller.dart';
import '../domain/producto.dart';

class ProductsRepository {
  ProductsRepository(this._auth);

  final AuthController _auth;

  Future<PaginaCatalogo<Producto>> listar({
    required String query,
    required int pagina,
    required int porPagina,
  }) async {
    final data = await _auth.authenticatedRequest(
      'GET',
      '/productos',
      queryParameters: {
        if (query.trim().isNotEmpty) 'q': query.trim(),
        'pagina': pagina,
        'por_pagina': porPagina,
        'orden': 'nombre',
      },
    );

    final items = (data['productos'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Producto.fromJson)
        .toList(growable: false);

    return PaginaCatalogo(
      items: items,
      total: (data['total'] as num?)?.toInt() ?? items.length,
      pagina: (data['pagina'] as num?)?.toInt() ?? pagina,
      porPagina: (data['por_pagina'] as num?)?.toInt() ?? porPagina,
    );
  }

  Future<void> crear(Producto producto) async {
    await _auth.authenticatedRequest(
      'POST',
      '/productos',
      data: producto.toRequest(),
    );
  }

  Future<void> actualizar(Producto producto) async {
    await _auth.authenticatedRequest(
      'PUT',
      '/productos/${producto.id}',
      data: producto.toRequest(includeEmpty: true),
    );
  }

  Future<void> eliminar(String id) async {
    await _auth.authenticatedRequest('DELETE', '/productos/$id');
  }
}
