import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../../core/widgets/app_text_field.dart';
import '../data/clients_controller.dart';
import '../domain/cliente.dart';
import '../domain/contribuyente.dart';

class ClienteFormPage extends StatefulWidget {
  const ClienteFormPage({required this.controller, this.cliente, super.key});

  final ClientsController controller;
  final Cliente? cliente;

  @override
  State<ClienteFormPage> createState() => _ClienteFormPageState();
}

class _ClienteFormPageState extends State<ClienteFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _rnc;
  late final TextEditingController _nombreComercial;
  late final TextEditingController _telefono;
  late final TextEditingController _correo;
  late final TextEditingController _direccion;
  late final TextEditingController _notas;

  bool _guardando = false;
  bool _consultando = false;
  String? _error;
  String? _rncError;
  Contribuyente? _contribuyente;

  bool get _editando => widget.cliente != null;

  @override
  void initState() {
    super.initState();
    final c = widget.cliente;
    _nombre = TextEditingController(text: c?.nombre ?? '');
    _rnc = TextEditingController(text: c?.rnc ?? '');
    _nombreComercial = TextEditingController(text: c?.nombreComercial ?? '');
    _telefono = TextEditingController(text: c?.telefono ?? '');
    _correo = TextEditingController(text: c?.correo ?? '');
    _direccion = TextEditingController(text: c?.direccion ?? '');
    _notas = TextEditingController(text: c?.notas ?? '');
  }

  @override
  void dispose() {
    _nombre.dispose();
    _rnc.dispose();
    _nombreComercial.dispose();
    _telefono.dispose();
    _correo.dispose();
    _direccion.dispose();
    _notas.dispose();
    super.dispose();
  }

  String? _validarRnc(String? value) {
    final rnc = value?.trim() ?? '';
    if (rnc.isEmpty) return null; // RNC opcional
    if (!RegExp(r'^\d{9}(\d{2})?$').hasMatch(rnc)) {
      return 'El RNC debe tener 9 u 11 dígitos.';
    }
    return null;
  }

  String? _validarCorreo(String? value) {
    final correo = value?.trim() ?? '';
    if (correo.isEmpty) return null;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      return 'Introduce un correo válido.';
    }
    return null;
  }

  Future<void> _consultarRnc() async {
    final rnc = _rnc.text.trim();
    if (rnc.isEmpty) {
      setState(() => _rncError = 'Escribe un RNC para consultar.');
      return;
    }

    final formato = _validarRnc(rnc);
    if (formato != null) {
      setState(() => _rncError = formato);
      return;
    }

    setState(() {
      _consultando = true;
      _rncError = null;
      _contribuyente = null;
    });

    try {
      final contribuyente = await widget.controller.consultarRnc(rnc);
      if (!mounted) return;

      setState(() {
        _contribuyente = contribuyente;
        if (_nombre.text.trim().isEmpty) {
          _nombre.text = contribuyente.nombre;
        }
        if (_nombreComercial.text.trim().isEmpty &&
            contribuyente.nombreComercial.isNotEmpty) {
          _nombreComercial.text = contribuyente.nombreComercial;
        }
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _rncError = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _rncError =
              'No fue posible consultar el RNC. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _consultando = false);
    }
  }

  Future<void> _guardar() async {
    if (_guardando || _consultando) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _guardando = true;
      _error = null;
    });

    final cliente = Cliente(
      id: widget.cliente?.id ?? '',
      nombre: _nombre.text.trim(),
      rnc: _rnc.text.trim().isEmpty ? null : _rnc.text.trim(),
      nombreComercial: _nombreComercial.text.trim(),
      telefono: _telefono.text.trim(),
      correo: _correo.text.trim(),
      direccion: _direccion.text.trim(),
      notas: _notas.text.trim(),
    );

    try {
      await widget.controller.guardar(cliente);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No fue posible guardar el cliente.');
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_editando ? 'Editar cliente' : 'Nuevo cliente')),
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
                          'Datos del cliente',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Nombre o razón social *',
                          controller: _nombre,
                          textCapitalization: TextCapitalization.words,
                          validator: (value) => (value?.trim().isEmpty ?? true)
                              ? 'El nombre es obligatorio.'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'RNC',
                          hintText: '9 u 11 dígitos',
                          controller: _rnc,
                          keyboardType: TextInputType.number,
                          validator: _validarRnc,
                          onChanged: (_) => setState(() {
                            _rncError = null;
                            _contribuyente = null;
                          }),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: AppButton(
                            label: 'Consultar RNC',
                            icon: Icons.search,
                            fullWidth: false,
                            isLoading: _consultando,
                            onPressed: (_consultando || _guardando)
                                ? null
                                : _consultarRnc,
                          ),
                        ),
                        if (_rncError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _rncError!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        if (_contribuyente != null)
                          _ResultadoRnc(contribuyente: _contribuyente!),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Nombre comercial',
                          controller: _nombreComercial,
                          textCapitalization: TextCapitalization.words,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Teléfono',
                          controller: _telefono,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Correo',
                          controller: _correo,
                          keyboardType: TextInputType.emailAddress,
                          validator: _validarCorreo,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Dirección',
                          controller: _direccion,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Notas',
                          controller: _notas,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: 3,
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
                    label: _editando ? 'Guardar cambios' : 'Crear cliente',
                    icon: Icons.save_outlined,
                    isLoading: _guardando,
                    onPressed: (_guardando || _consultando) ? null : _guardar,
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

class _ResultadoRnc extends StatelessWidget {
  const _ResultadoRnc({required this.contribuyente});

  final Contribuyente contribuyente;

  @override
  Widget build(BuildContext context) {
    final detalles = <String>[
      'RNC ${contribuyente.rnc}',
      if (contribuyente.estado.isNotEmpty) 'Estado: ${contribuyente.estado}',
      if (contribuyente.actividadEconomica.isNotEmpty)
        'Actividad: ${contribuyente.actividadEconomica}',
      if (contribuyente.regimenPagos.isNotEmpty)
        'Régimen: ${contribuyente.regimenPagos}',
      if (contribuyente.facturadorElectronico != null)
        'Facturador electrónico: ${contribuyente.facturadorElectronico}',
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.verified_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    contribuyente.nombre,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const AppStatusBadge(
                  label: 'Encontrado',
                  tone: AppStatusTone.success,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final detalle in detalles)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  detalle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

