import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/pagina_catalogo.dart';
import '../network/api_exception.dart';

class PagedCatalogController<T> extends ChangeNotifier {
  PagedCatalogController({required this.fetch, this.porPagina = 20});

  final CatalogFetcher<T> fetch;
  final int porPagina;

  final List<T> items = [];
  int pagina = 1;
  int total = 0;
  bool cargando = false;
  String? error;
  String query = '';

  Timer? _debounce;
  int _solicitud = 0;
  bool _cerrado = false;

  bool get hayAnterior => pagina > 1;
  bool get haySiguiente => pagina * porPagina < total;
  int get totalPaginas => total == 0 ? 1 : (total / porPagina).ceil();

  Future<void> cargar({int? pagina}) async {
    final destino = pagina ?? this.pagina;
    final solicitud = ++_solicitud;

    cargando = true;
    error = null;
    _notificar();

    try {
      final resultado = await fetch(
        query: query,
        pagina: destino,
        porPagina: porPagina,
      );
      if (_cerrado || solicitud != _solicitud) return;

      items
        ..clear()
        ..addAll(resultado.items);
      this.pagina = resultado.pagina;
      total = resultado.total;
    } on ApiException catch (e) {
      if (_cerrado || solicitud != _solicitud) return;
      error = e.message;
    } catch (_) {
      if (_cerrado || solicitud != _solicitud) return;
      error = 'No fue posible cargar la información. Inténtalo de nuevo.';
    } finally {
      if (!_cerrado && solicitud == _solicitud) {
        cargando = false;
        _notificar();
      }
    }
  }

  void buscar(String value) {
    query = value.trim();
    _debounce?.cancel();
    _solicitud++;
    _debounce = Timer(const Duration(milliseconds: 350), () {
      cargar(pagina: 1);
    });
  }

  Future<void> refrescar() => cargar();

  Future<void> recargarTrasEliminar() =>
      cargar(pagina: items.length == 1 && pagina > 1 ? pagina - 1 : pagina);

  void _notificar() {
    if (!_cerrado) notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    _debounce?.cancel();
    super.dispose();
  }
}
