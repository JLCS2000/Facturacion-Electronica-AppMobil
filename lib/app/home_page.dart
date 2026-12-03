import 'package:flutter/material.dart';

import '../core/widgets/module_placeholder.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const modules = <(String, IconData)>[
    ('Cuenta y sesión', Icons.person_outline),
    ('Clientes', Icons.people_outline),
    ('Productos', Icons.inventory_2_outlined),
    ('Emitir factura', Icons.receipt_long_outlined),
    ('Mis facturas', Icons.folder_open_outlined),
    ('Dashboard', Icons.bar_chart_outlined),
    ('Perfil y comunidad', Icons.forum_outlined),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('FACe')),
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
                  builder: (_) => ModulePlaceholder(title: name),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
