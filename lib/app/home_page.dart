import 'package:flutter/material.dart';

import '../core/widgets/module_placeholder.dart';
import '../features/auth/data/auth_controller.dart';
import '../features/auth/presentation/auth_page.dart';
import '../features/clients/presentation/clients_page.dart';
import '../features/products/presentation/products_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({required this.auth, super.key});
  final AuthController auth;

  static const modules = <(String, IconData)>[
    ('Clientes', Icons.people_outline),
    ('Productos', Icons.inventory_2_outlined),
    ('Emitir factura', Icons.receipt_long_outlined),
    ('Mis facturas', Icons.folder_open_outlined),
    ('Dashboard', Icons.bar_chart_outlined),
    ('Perfil y comunidad', Icons.forum_outlined),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('FACe'),
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'change') {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AuthPage(auth: auth, mode: AuthMode.change),
                ),
              );
            } else {
              try {
                await auth.logout();
              } catch (_) {}
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'change', child: Text('Cambiar clave')),
            PopupMenuItem(value: 'logout', child: Text('Cerrar sesión')),
          ],
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Facturación electrónica',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text('Base del proyecto · Grupo 6 – Los Devs'),
        const SizedBox(height: 8),
        const Text('Los módulos están pendientes de implementación.'),
        const SizedBox(height: 16),
        for (final (name, icon) in modules)
          Card(
            child: ListTile(
              leading: Icon(icon),
              title: Text(name),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => switch (name) {
                    'Clientes' => ClientsPage(auth: auth),
                    'Productos' => ProductsPage(auth: auth),
                    _ => ModulePlaceholder(title: name),
                  },
                ),
              ),
            ),
          ),
      ],
    ),
  );
}