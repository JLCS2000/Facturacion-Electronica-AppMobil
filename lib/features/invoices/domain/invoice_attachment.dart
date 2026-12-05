import '../../../core/network/api_exception.dart';

class InvoiceAttachment {
  const InvoiceAttachment({
    required this.id,
    required this.url,
    required this.category,
    required this.mime,
    this.description,
    this.created,
  });

  final String id;
  final String url;
  final String category;
  final String? mime;
  final String? description;
  final String? created;

  factory InvoiceAttachment.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawUrl = json['url'];
    if ((rawId is! String && rawId is! num) ||
        rawUrl is! String ||
        rawUrl.trim().isEmpty) {
      throw const ApiException('El servidor devolvió un adjunto incompleto.');
    }
    return InvoiceAttachment(
      id: rawId.toString(),
      url: rawUrl,
      category: json['categoria']?.toString() ?? 'otro',
      mime: json['mime']?.toString(),
      description: json['descripcion']?.toString(),
      created: json['creado']?.toString(),
    );
  }
}
