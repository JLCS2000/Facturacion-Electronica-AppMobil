import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../auth/data/auth_controller.dart';
import '../data/invoices_repository.dart';
import '../domain/invoice_summary.dart';
import 'invoice_attachments_page.dart';

class InvoicesPage extends StatefulWidget {
  const InvoicesPage({required this.auth, super.key});

  final AuthController auth;

  @override
  State<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends State<InvoicesPage> {
  late final InvoicesRepository _repository = InvoicesRepository(widget.auth);
  final List<InvoiceSummary> _invoices = [];
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _page = 0;
  int _total = 0;

  bool get _hasMore => _invoices.length < _total;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool append = false}) async {
    if (_loadingMore || (append && !_hasMore)) return;
    if (append) {
      setState(() {
        _loadingMore = true;
        _error = null;
      });
    } else {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final result = await _repository.list(page: append ? _page + 1 : 1);
      if (!mounted) return;
      setState(() {
        if (!append) _invoices.clear();
        final known = _invoices.map((item) => item.id).toSet();
        _invoices.addAll(result.invoices.where((item) => known.add(item.id)));
        _page = result.page;
        _total = result.total;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _open(InvoiceSummary invoice) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            InvoiceAttachmentsPage(auth: widget.auth, invoice: invoice),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Mis facturas')),
      body: _loading && _invoices.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _invoices.isEmpty
          ? _LoadError(message: _error!, onRetry: _load)
          : _invoices.isEmpty
          ? const Center(child: Text('Aún no tienes facturas.'))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: _invoices.length + (_hasMore ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index == _invoices.length) {
                    return Center(
                      child: TextButton.icon(
                        onPressed: _loadingMore
                            ? null
                            : () => _load(append: true),
                        icon: _loadingMore
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.expand_more),
                        label: Text(_loadingMore ? 'Cargando…' : 'Cargar más'),
                      ),
                    );
                  }
                  final invoice = _invoices[index];
                  return AppCard(
                    onTap: () => _open(invoice),
                    child: Row(
                      children: [
                        const Icon(Icons.receipt_long_outlined),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                invoice.ncf ?? 'Factura ${invoice.id}',
                                style: theme.textTheme.titleMedium,
                              ),
                              if (invoice.date case final date?)
                                Text(date, style: theme.textTheme.bodySmall),
                              if (invoice.total case final total?)
                                Text('RD\$ ${total.toStringAsFixed(2)}'),
                              if (invoice.status case final status?)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: AppStatusBadge(
                                    label: status,
                                    tone: AppStatusTone.neutral,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    ),
  );
}
