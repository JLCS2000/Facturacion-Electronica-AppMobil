import '../../../core/network/api_exception.dart';

class NewsItem {
  const NewsItem({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    this.date,
    this.sourceUrl,
    this.content,
  });

  final int id;
  final String title;
  final String description;
  final String? imageUrl;
  final String? date;
  final String? sourceUrl;
  final String? content;

  factory NewsItem.fromJson(Map<String, dynamic> json, {int? fallbackId}) {
    final rawId = json['id'];
    final id = rawId is num
        ? rawId.toInt()
        : int.tryParse('$rawId') ?? fallbackId;
    final title = json['titulo'];
    if (id == null || title is! String || title.trim().isEmpty) {
      throw const ApiException('La noticia recibida no tiene datos válidos.');
    }
    return NewsItem(
      id: id,
      title: title.trim(),
      description: json['descripcion']?.toString() ?? '',
      imageUrl: json['imagen']?.toString(),
      date: json['fecha']?.toString(),
      sourceUrl: json['url']?.toString(),
      content: json['contenido']?.toString(),
    );
  }
}
