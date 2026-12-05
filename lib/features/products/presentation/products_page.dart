import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../../core/widgets/catalog_list_view.dart';
import '../../auth/data/auth_controller.dart';
import '../data/products_controller.dart';
import '../data/products_repository.dart';
import '../domain/producto.dart';
import 'producto_form_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({required this.auth, super.key});

  final AuthController auth;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late final ProductsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ProductsController(ProductsRepository(widget.auth));
    _controller.cargar();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario([Producto? producto]) async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            ProductoFormPage(controller: _controller, producto: producto),
      ),
    );

    if (guardado == true && mounted) {
      await _controller.refrescar();
      if (mounted) {
        _mensaje(
          producto == null ? 'Producto creado.' : 'Producto actualizado.',
        );
      }
    }
  }

  Future<void> _eliminar(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Seguro que deseas eliminar "${producto.nombre}"? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await _controller.eliminar(producto.id);
      if (mounted) _mensaje('Producto eliminado.');
    } on ApiException catch (e) {
      if (mounted) _mensaje(e.message, error: true);
    } catch (_) {
      if (mounted) {
        _mensaje('No fue posible eliminar el producto.', error: true);
      }
    }
  }

  void _mensaje(String texto, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          backgroundColor: error ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Productos'),
      actions: [
        IconButton(
          onPressed: () => _abrirFormulario(),
          tooltip: 'Nuevo producto',
          icon: const Icon(Icons.add_box_outlined),
        ),
      ],
    ),
    body: SafeArea(
      child: CatalogListView<Producto>(
        controller: _controller,
        icon: Icons.inventory_2_outlined,
        searchLabel: 'Buscar productos',
        searchHint: 'Nombre, código o descripción',
        countLabel: (total) =>
            '$total ${total == 1 ? 'producto' : 'productos'}',
        loadingTitle: 'Cargando productos...',
        emptyTitle: 'Aún no hay productos',
        emptyMessage: 'Crea el primer producto o servicio.',
        errorTitle: 'No se pudieron cargar los productos',
        emptyActionLabel: 'Crear producto',
        onEmptyAction: () => _abrirFormulario(),
        itemBuilder: (context, producto) => _ProductoCard(
          producto: producto,
          onEdit: () => _abrirFormulario(producto),
          onDelete: () => _eliminar(producto),
        ),
      ),
    ),
  );
}

class _ProductoCard extends StatelessWidget {
  const _ProductoCard({
    required this.producto,
    required this.onEdit,
    required this.onDelete,
  });

  final Producto producto;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onEdit,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: theme.colorScheme.secondaryContainer,
            foregroundColor: theme.colorScheme.secondary,
            child: Icon(
              producto.bienServicio == 2
                  ? Icons.design_services_outlined
                  : Icons.inventory_2_outlined,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (producto.codigo != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Código ${producto.codigo}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (producto.categoria.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(producto.categoria, style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatoRd(producto.precio),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppStatusBadge(
                      label: '${producto.tasaItbis}% ITBIS',
                      tone: AppStatusTone.neutral,
                    ),
                    AppStatusBadge(
                      label: producto.activo ? 'Activo' : 'Inactivo',
                      tone: producto.activo
                          ? AppStatusTone.success
                          : AppStatusTone.neutral,
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Acciones',
            onSelected: (value) {
              if (value == 'editar') onEdit();
              if (value == 'eliminar') onDelete();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'editar', child: Text('Editar')),
              PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
            ],
          ),
        ],
      ),
    );
  }
}
