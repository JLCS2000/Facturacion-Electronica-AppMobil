import 'package:flutter/material.dart';

import '../state/paged_catalog_controller.dart';
import 'app_text_field.dart';
import 'catalog_feedback.dart';
import 'pagination_bar.dart';

class CatalogListView<T> extends StatefulWidget {
  const CatalogListView({
    required this.controller,
    required this.icon,
    required this.searchLabel,
    required this.searchHint,
    required this.countLabel,
    required this.loadingTitle,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.errorTitle,
    required this.itemBuilder,
    this.emptyActionLabel,
    this.onEmptyAction,
    super.key,
  });

  final PagedCatalogController<T> controller;
  final IconData icon;
  final String searchLabel;
  final String searchHint;
  final String Function(int total) countLabel;
  final String loadingTitle;
  final String emptyTitle;
  final String emptyMessage;
  final String errorTitle;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  @override
  State<CatalogListView<T>> createState() => _CatalogListViewState<T>();
}

class _CatalogListViewState<T> extends State<CatalogListView<T>> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final c = widget.controller;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: AppTextField(
              label: widget.searchLabel,
              hintText: widget.searchHint,
              controller: _search,
              prefixIcon: Icons.search,
              onChanged: c.buscar,
            ),
          ),
          if (c.cargando && c.items.isNotEmpty)
            const LinearProgressIndicator(minHeight: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  widget.countLabel(c.total),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const Spacer(),
                if (c.totalPaginas > 1)
                  Text(
                    'Página ${c.pagina} de ${c.totalPaginas}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
              ],
            ),
          ),
          Expanded(child: _contenido(c)),
        ],
      );
    },
  );

  Widget _contenido(PagedCatalogController<T> c) {
    if (c.cargando && c.items.isEmpty) {
      return CatalogFeedback(
        icon: widget.icon,
        title: widget.loadingTitle,
        isLoading: true,
      );
    }

    if (c.error != null) {
      return CatalogFeedback(
        icon: Icons.cloud_off_outlined,
        iconColor: Theme.of(context).colorScheme.error,
        title: widget.errorTitle,
        message: c.error,
        actionLabel: 'Reintentar',
        onAction: c.refrescar,
      );
    }

    if (c.items.isEmpty) {
      return CatalogFeedback(
        icon: widget.icon,
        title: c.query.isEmpty ? widget.emptyTitle : 'Sin resultados',
        message: c.query.isEmpty
            ? widget.emptyMessage
            : 'Prueba con otra búsqueda.',
        actionLabel: c.query.isEmpty
            ? widget.emptyActionLabel
            : 'Limpiar búsqueda',
        onAction: c.query.isEmpty ? widget.onEmptyAction : _limpiarBusqueda,
      );
    }

    return RefreshIndicator(
      onRefresh: c.refrescar,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: c.items.length + (c.totalPaginas > 1 ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index == c.items.length) {
            return PaginationBar(
              page: c.pagina,
              totalPages: c.totalPaginas,
              onPrevious: c.hayAnterior
                  ? () => c.cargar(pagina: c.pagina - 1)
                  : null,
              onNext: c.haySiguiente
                  ? () => c.cargar(pagina: c.pagina + 1)
                  : null,
            );
          }
          return widget.itemBuilder(context, c.items[index]);
        },
      ),
    );
  }

  void _limpiarBusqueda() {
    _search.clear();
    widget.controller.buscar('');
  }
}
