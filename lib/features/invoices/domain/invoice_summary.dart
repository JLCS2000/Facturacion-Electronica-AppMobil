import '../../../core/network/api_exception.dart';

class InvoiceSummary {
  const InvoiceSummary({
    required this.id,
    required this.ncf,
    required this.type,
    required this.date,
    required this.total,
    required this.status,
  });

  final String id;
  final String? ncf;
  final String? type;
  final String? date;
  final num? total;
  final String? status;

  factory InvoiceSummary.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String && id is! num) {
      throw const ApiException(
        'La factura no incluye un identificador válido.',
      );
    }
    return InvoiceSummary(
      id: id.toString(),
      ncf: json['ncf']?.toString(),
      type: json['tipo_ecf']?.toString(),
      date: json['fecha_emision']?.toString(),
      total: json['total'] is num ? json['total'] as num : null,
      status: json['estado_dgii']?.toString(),
    );
  }
}
