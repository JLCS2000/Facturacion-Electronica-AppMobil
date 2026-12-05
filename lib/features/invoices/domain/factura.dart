class Factura {
  const Factura({
    required this.id,
    required this.uid,
    required this.tipoEcf,
    required this.tipoNombre,
    required this.ncf,
    required this.fechaEmision,
    required this.subtotal,
    required this.totalItbis,
    required this.total,
    required this.estadoDgii,
  });

  final String id;
  final String uid;
  final String tipoEcf;
  final String tipoNombre;
  final String ncf;
  final String fechaEmision;
  final double subtotal;
  final double totalItbis;
  final double total;
  final String estadoDgii;

  factory Factura.fromJson(Map<String, dynamic> json) => Factura(
        id: json['id']?.toString() ?? '',
        uid: json['uid']?.toString() ?? '',
        tipoEcf: json['tipo_ecf']?.toString() ?? '',
        tipoNombre: json['tipo_nombre']?.toString() ?? '',
        ncf: json['ncf']?.toString() ?? '',
        fechaEmision: json['fecha_emision']?.toString() ?? '',
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
        totalItbis: (json['total_itbis'] as num?)?.toDouble() ?? 0.0,
        total: (json['total'] as num?)?.toDouble() ?? 0.0,
        estadoDgii: json['estado_dgii']?.toString() ?? 'enviado',
      );
}
