class Contribuyente {
  const Contribuyente({
    required this.rnc,
    required this.nombre,
    this.nombreComercial = '',
    this.categoria = '',
    this.regimenPagos = '',
    this.estado = '',
    this.actividadEconomica = '',
    this.facturadorElectronico,
  });

  final String rnc;
  final String nombre;
  final String nombreComercial;
  final String categoria;
  final String regimenPagos;
  final String estado;
  final String actividadEconomica;
  final String? facturadorElectronico;

  factory Contribuyente.fromJson(Map<String, dynamic> json) => Contribuyente(
    rnc: json['rnc']?.toString() ?? '',
    nombre: json['nombre']?.toString() ?? '',
    nombreComercial: json['nombre_comercial']?.toString() ?? '',
    categoria: json['categoria']?.toString() ?? '',
    regimenPagos: json['regimen_pagos']?.toString() ?? '',
    estado: json['estado']?.toString() ?? '',
    actividadEconomica: json['actividad_economica']?.toString() ?? '',
    facturadorElectronico: _textOrNull(json['facturador_electronico']),
  );

  static String? _textOrNull(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
