import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_controller.dart';
import '../domain/invoice_attachment.dart';
import '../domain/invoice_summary.dart';

class InvoicePage {
  const InvoicePage({
    required this.invoices,
    required this.total,
    required this.page,
  });

  final List<InvoiceSummary> invoices;
  final int total;
  final int page;
}

class InvoicesRepository {
  InvoicesRepository(this._auth);

  final AuthController _auth;

  Future<InvoicePage> list({required int page, int pageSize = 50}) async {
    final data = await _auth.authenticatedRequest(
      'GET',
      '/facturas',
      queryParameters: {'pagina': page, 'por_pagina': pageSize},
    );
    final rawInvoices = data['facturas'];
    if (rawInvoices is! List) {
      throw const ApiException('La respuesta no incluye la lista de facturas.');
    }
    final invoices = rawInvoices
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const ApiException('La lista contiene una factura inválida.');
          }
          return InvoiceSummary.fromJson(item);
        })
        .toList(growable: false);
    final total = data['total'];
    final returnedPage = data['pagina'];
    if (total is! num || returnedPage is! num) {
      throw const ApiException('La paginación de facturas no es válida.');
    }
    return InvoicePage(
      invoices: invoices,
      total: total.toInt(),
      page: returnedPage.toInt(),
    );
  }

  Future<List<InvoiceAttachment>> listAttachments(String invoiceId) async {
    final data = await _auth.authenticatedRequest(
      'GET',
      '/facturas/${Uri.encodeComponent(invoiceId)}/adjuntos',
    );
    final rawAttachments = data['adjuntos'];
    if (rawAttachments is! List) {
      throw const ApiException('La respuesta no incluye los adjuntos.');
    }
    return rawAttachments
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const ApiException('La lista contiene un adjunto inválido.');
          }
          return InvoiceAttachment.fromJson(item);
        })
        .toList(growable: false);
  }

  Future<InvoiceAttachment> uploadPhoto({
    required String invoiceId,
    required String filePath,
    required String fileName,
    required String mimeType,
    required String description,
    required void Function(int sent, int total) onSendProgress,
    required CancelToken cancelToken,
  }) async {
    final data = await _auth.authenticatedUpload(
      '/facturas/${Uri.encodeComponent(invoiceId)}/adjuntos',
      fieldName: 'archivo',
      filePath: filePath,
      fileName: fileName,
      mimeType: mimeType,
      fields: {'categoria': 'foto', 'descripcion': description},
      onSendProgress: onSendProgress,
      cancelToken: cancelToken,
    );
    final rawAttachment = data['adjunto'];
    if (rawAttachment is! Map<String, dynamic>) {
      throw const ApiException('El servidor no confirmó el adjunto.');
    }
    return InvoiceAttachment.fromJson(rawAttachment);
  }
}
