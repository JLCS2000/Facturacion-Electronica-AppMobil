//Modelo para producto
class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.tasaItbis,
    this.codigo,
    this.descripcion = '',
    this.categoria = '',
    this.bienServicio = 1,
    this.activo = true,
  });

  final String id;
  final String nombre;
  final double precio;
  final int tasaItbis;
  final String? codigo;
  final String descripcion;
  final String categoria;
  final int bienServicio; // 1 = producto, 2 = servicio
  final bool activo;

  factory Producto.fromJson(Map<String, dynamic> json) => Producto(
    id: json['id']?.toString() ?? '',
    nombre: json['nombre']?.toString() ?? '',
    precio: (json['precio'] as num?)?.toDouble() ?? 0,
    tasaItbis: (json['tasa_itbis'] as num?)?.toInt() ?? 18,
    codigo: _textOrNull(json['codigo']),
    descripcion: json['descripcion']?.toString() ?? '',
    categoria: json['categoria']?.toString() ?? '',
    bienServicio:
        (json['bien_servicio'] as num?)?.toInt() ??
        (json['tipo']?.toString() == 'servicio' ? 2 : 1),
    activo: json['activo'] as bool? ?? true,
  );

  Map<String, dynamic> toRequest({bool includeEmpty = false}) => {
    'nombre': nombre.trim(),
    'precio': precio,
    'tasa_itbis': tasaItbis,
    'bien_servicio': bienServicio,
    'activo': activo,
    if (includeEmpty || (codigo?.trim().isNotEmpty ?? false))
      'codigo': codigo?.trim() ?? '',
    if (includeEmpty || descripcion.trim().isNotEmpty)
      'descripcion': descripcion.trim(),
    if (includeEmpty || categoria.trim().isNotEmpty)
      'categoria': categoria.trim(),
  };

  static String? _textOrNull(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
