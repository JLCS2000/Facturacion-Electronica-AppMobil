import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../data/products_controller.dart';
import '../domain/producto.dart';

class ProductoFormPage extends StatefulWidget {
  const ProductoFormPage({required this.controller, this.producto, super.key});

  final ProductsController controller;
  final Producto? producto;

  @override
  State<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _ProductoFormPageState extends State<ProductoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _precio;
  late final TextEditingController _codigo;
  late final TextEditingController _descripcion;
  late final TextEditingController _categoria;

  late int _tasaItbis;
  late int _bienServicio;
  late bool _activo;

  bool _guardando = false;
  String? _error;

  bool get _editando => widget.producto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.producto;
    _nombre = TextEditingController(text: p?.nombre ?? '');
    _precio = TextEditingController(
      text: p == null ? '' : p.precio.toStringAsFixed(2),
    );
    _codigo = TextEditingController(text: p?.codigo ?? '');
    _descripcion = TextEditingController(text: p?.descripcion ?? '');
    _categoria = TextEditingController(text: p?.categoria ?? '');
    _tasaItbis = p?.tasaItbis ?? 18;
    _bienServicio = p?.bienServicio ?? 1;
    _activo = p?.activo ?? true;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _codigo.dispose();
    _descripcion.dispose();
    _categoria.dispose();
    super.dispose();
  }

  String? _validarNombre(String? value) {
    final nombre = value?.trim() ?? '';
    if (nombre.isEmpty) return 'El nombre es obligatorio.';
    if (nombre.length > 80) return 'El nombre admite máximo 80 caracteres.';
    return null;
  }

  String? _validarPrecio(String? value) {
    final texto = (value ?? '').trim().replaceAll(',', '.');
    final precio = double.tryParse(texto);
    if (precio == null) return 'Introduce un precio válido.';
    // Swagger solo exige que sea número y se rechazan negativos
    if (precio < 0) return 'El precio no puede ser negativo.';
    return null;
  }

  Future<void> _guardar() async {
    if (_guardando || !_formKey.currentState!.validate()) return;

    setState(() {
      _guardando = true;
      _error = null;
    });

    final producto = Producto(
      id: widget.producto?.id ?? '',
      nombre: _nombre.text.trim(),
      precio: double.parse(_precio.text.trim().replaceAll(',', '.')),
      codigo: _codigo.text.trim().isEmpty ? null : _codigo.text.trim(),
      descripcion: _descripcion.text.trim(),
      categoria: _categoria.text.trim(),
      tasaItbis: _tasaItbis,
      bienServicio: _bienServicio,
      activo: _activo,
    );

    try {
      await widget.controller.guardar(producto);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      // Se conservan los valores ante 409, 422 o error de red
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No fue posible guardar el producto.');
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final precioActual = double.tryParse(
      _precio.text.trim().replaceAll(',', '.'),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Datos del producto',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'Nombre *',
                            controller: _nombre,
                            textCapitalization: TextCapitalization.sentences,
                            validator: _validarNombre,
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            label: 'Precio sin ITBIS *',
                            controller: _precio,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: _validarPrecio,
                            onChanged: (_) => setState(() {}),
                          ),
                          if (precioActual != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                'Precio con ITBIS: '
                                '${formatoRd(precioActual * (1 + _tasaItbis / 100))}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          const SizedBox(height: 12),
                          AppTextField(
                            label: 'Código',
                            controller: _codigo,
                            textCapitalization: TextCapitalization.characters,
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            label: 'Categoría',
                            controller: _categoria,
                            textCapitalization: TextCapitalization.words,
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            label: 'Descripción',
                            controller: _descripcion,
                            textCapitalization: TextCapitalization.sentences,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            initialValue: _tasaItbis,
                            decoration: const InputDecoration(
                              labelText: 'ITBIS',
                            ),
                            items: const [
                              DropdownMenuItem(value: 18, child: Text('18 %')),
                              DropdownMenuItem(value: 16, child: Text('16 %')),
                              DropdownMenuItem(
                                value: 0,
                                child: Text('Exento (0 %)'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() => _tasaItbis = value ?? 18);
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            initialValue: _bienServicio,
                            decoration: const InputDecoration(
                              labelText: 'Tipo',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 1,
                                child: Text('Producto'),
                              ),
                              DropdownMenuItem(
                                value: 2,
                                child: Text('Servicio'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() => _bienServicio = value ?? 1);
                            },
                          ),
                          const SizedBox(height: 4),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Producto activo'),
                            subtitle: const Text(
                              'Puedes desactivarlo sin eliminarlo.',
                            ),
                            value: _activo,
                            onChanged: (value) {
                              setState(() => _activo = value);
                            },
                          ),
                        ],
                      ),
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: _editando ? 'Guardar cambios' : 'Crear producto',
                      icon: Icons.save_outlined,
                      isLoading: _guardando,
                      onPressed: _guardando ? null : _guardar,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
