import '../../../core/models/pagina_catalogo.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_controller.dart';
import '../domain/cliente.dart';
import '../domain/contribuyente.dart';

class ClientsRepository {
  ClientsRepository(this._auth);

  final AuthController _auth;

  Future<PaginaCatalogo<Cliente>> listar({
    required String query,
    required int pagina,
    required int porPagina,
  }) async {
    final data = await _auth.authenticatedRequest(
      'GET',
      '/clientes',
      queryParameters: {
        if (query.trim().isNotEmpty) 'q': query.trim(),
        'pagina': pagina,
        'por_pagina': porPagina,
        'orden': 'nombre',
      },
    );

    final items = (data['clientes'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Cliente.fromJson)
        .toList(growable: false);

    return PaginaCatalogo(
      items: items,
      total: (data['total'] as num?)?.toInt() ?? items.length,
      pagina: (data['pagina'] as num?)?.toInt() ?? pagina,
      porPagina: (data['por_pagina'] as num?)?.toInt() ?? porPagina,
    );
  }

  Future<void> crear(Cliente cliente) async {
    await _auth.authenticatedRequest(
      'POST',
      '/clientes',
      data: cliente.toRequest(),
    );
  }

  Future<void> actualizar(Cliente cliente) async {
    await _auth.authenticatedRequest(
      'PUT',
      '/clientes/${cliente.id}',
      data: cliente.toRequest(includeEmpty: true),
    );
  }

  Future<Contribuyente> consultarRnc(String rnc) async {
    final data = await _auth.enrollmentRequest(
      'GET',
      '/rnc/${Uri.encodeComponent(rnc)}',
    );

    final json = data['contribuyente'];
    if (json is Map<String, dynamic>) return Contribuyente.fromJson(json);
    throw const ApiException(
      'La consulta no devolvió los datos del contribuyente.',
    );
  }

  Future<void> eliminar(String id) async {
    await _auth.authenticatedRequest('DELETE', '/clientes/$id');
  }
}
