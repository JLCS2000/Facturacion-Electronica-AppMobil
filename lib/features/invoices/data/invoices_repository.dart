import 'dart:io';

import 'package:path_provider/path_provider.dart';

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

    final items = <Factura>[];
    for (final item in rawFacturas) {
      if (item is! Map<String, dynamic>) {
        throw const ApiException(
          'La respuesta del servidor incluye una factura con formato inválido.',
        );
      }
      try {
        items.add(Factura.fromJson(item));
      } on FormatException catch (e) {
        throw ApiException('Error al procesar la factura: ${e.message}');
      }
    }

    return PaginaCatalogo(
      items: items,
      total: total.toInt(),
      pagina: paginaResp.toInt(),
      porPagina: porPagina,
    );
  }

  Future<Factura> obtenerDetalle(String id) async {
    final data = await _auth.authenticatedRequest(
      'GET',
      '/facturas/$id',
    );

    if (data['ok'] != true) {
      throw const ApiException(
        'La respuesta del servidor no indicó éxito al consultar la factura.',
      );
    }

    final jsonFactura = data['factura'];
    if (jsonFactura is! Map<String, dynamic>) {
      throw const ApiException(
        'La respuesta del servidor no incluye los datos de la factura.',
      );
    }

    try {
      return Factura.fromJson(jsonFactura);
    } on FormatException catch (e) {
      throw ApiException(
        'Error al procesar el detalle de la factura: ${e.message}',
      );
    }
  }

  Future<String> descargarYGuardarPdf(String id) async {
    final bytes = await _auth.downloadBytes('/facturas/$id/pdf');
    if (bytes.length < 4) {
      throw const ApiException(
        'El archivo PDF descargado está vacío o incompleto.',
      );
    }
    // Validar %PDF magic numbers: [37, 80, 68, 70]
    if (bytes[0] != 37 || bytes[1] != 80 || bytes[2] != 68 || bytes[3] != 70) {
      throw const ApiException(
        'El archivo descargado no tiene un formato PDF válido.',
      );
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/factura_$id.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  Future<void> compartir(String id) async {
    final data = await _auth.authenticatedRequest(
      'POST',
      '/facturas/$id/compartir',
    );

    if (data['ok'] != true) {
      throw const ApiException(
        'La respuesta del servidor no indicó éxito al compartir la factura.',
      );
    }
  }
}
