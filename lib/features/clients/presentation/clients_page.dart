import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/catalog_list_view.dart';
import '../../auth/data/auth_controller.dart';
import '../data/clients_controller.dart';
import '../data/clients_repository.dart';
import '../domain/cliente.dart';
import 'cliente_form_page.dart';

class ClientsPage extends StatefulWidget {
  const ClientsPage({required this.auth, super.key});

  final AuthController auth;

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  late final ClientsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ClientsController(ClientsRepository(widget.auth));
    _controller.cargar();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario([Cliente? cliente]) async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            ClienteFormPage(controller: _controller, cliente: cliente),
      ),
    );

    if (guardado == true && mounted) {
      await _controller.refrescar();
      if (mounted) {
        _mensaje(cliente == null ? 'Cliente creado.' : 'Cliente actualizado.');
      }
    }
  }

  Future<void> _eliminar(Cliente cliente) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar cliente'),
        content: Text(
          '¿Seguro que deseas eliminar a ${cliente.nombre}? '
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
      await _controller.eliminar(cliente.id);
      if (mounted) _mensaje('Cliente eliminado.');
    } on ApiException catch (e) {
      if (mounted) _mensaje(e.message, error: true);
    } catch (_) {
      if (mounted) _mensaje('No fue posible eliminar el cliente.', error: true);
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
      title: const Text('Clientes'),
      actions: [
        IconButton(
          onPressed: () => _abrirFormulario(),
          tooltip: 'Nuevo cliente',
          icon: const Icon(Icons.person_add_alt_1_outlined),
        ),
      ],
    ),
    body: SafeArea(
      child: CatalogListView<Cliente>(
        controller: _controller,
        icon: Icons.people_outline,
        searchLabel: 'Buscar clientes',
        searchHint: 'Nombre, RNC o correo',
        countLabel: (total) => '$total ${total == 1 ? 'cliente' : 'clientes'}',
        loadingTitle: 'Cargando clientes...',
        emptyTitle: 'Aún no hay clientes',
        emptyMessage: 'Crea el primer cliente para empezar a facturar.',
        errorTitle: 'No se pudieron cargar los clientes',
        emptyActionLabel: 'Crear cliente',
        onEmptyAction: () => _abrirFormulario(),
        itemBuilder: (context, cliente) => _ClienteCard(
          cliente: cliente,
          onEdit: () => _abrirFormulario(cliente),
          onDelete: () => _eliminar(cliente),
        ),
      ),
    ),
  );
}

class _ClienteCard extends StatelessWidget {
  const _ClienteCard({
    required this.cliente,
    required this.onEdit,
    required this.onDelete,
  });

  final Cliente cliente;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final detalle = [
      cliente.correo,
      cliente.telefono,
    ].where((value) => value.isNotEmpty).join(' · ');

    return AppCard(
      onTap: onEdit,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            foregroundColor: Theme.of(context).colorScheme.secondary,
            child: const Icon(Icons.business_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cliente.nombre,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  cliente.rnc == null ? 'Sin RNC' : 'RNC ${cliente.rnc}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (detalle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    detalle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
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