//Modelo de clientes
class Cliente {
  const Cliente({
    required this.id,
    required this.nombre,
    this.rnc,
    this.nombreComercial = '',
    this.telefono = '',
    this.correo = '',
    this.direccion = '',
    this.notas = '',
  });

  final String id;
  final String nombre;
  final String? rnc;
  final String nombreComercial;
  final String telefono;
  final String correo;
  final String direccion;
  final String notas;

  factory Cliente.fromJson(Map<String, dynamic> json) => Cliente(
    id: json['id']?.toString() ?? '',
    nombre: json['nombre']?.toString() ?? '',
    rnc: _textOrNull(json['rnc']),
    nombreComercial: json['nombre_comercial']?.toString() ?? '',
    telefono: json['telefono']?.toString() ?? '',
    correo: json['correo']?.toString() ?? '',
    direccion: json['direccion']?.toString() ?? '',
    notas: json['notas']?.toString() ?? '',
  );

  Map<String, dynamic> toRequest({bool includeEmpty = false}) => {
    'nombre': nombre.trim(),
    if (includeEmpty || (rnc?.trim().isNotEmpty ?? false))
      'rnc': rnc?.trim() ?? '',
    if (includeEmpty || nombreComercial.trim().isNotEmpty)
      'nombre_comercial': nombreComercial.trim(),
    if (includeEmpty || telefono.trim().isNotEmpty) 'telefono': telefono.trim(),
    if (includeEmpty || correo.trim().isNotEmpty) 'correo': correo.trim(),
    if (includeEmpty || direccion.trim().isNotEmpty)
      'direccion': direccion.trim(),
    if (includeEmpty || notas.trim().isNotEmpty) 'notas': notas.trim(),
  };

  static String? _textOrNull(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
