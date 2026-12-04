class PaginaCatalogo<T> {
  const PaginaCatalogo({
    required this.items,
    required this.total,
    required this.pagina,
    required this.porPagina,
  });

  final List<T> items;
  final int total;
  final int pagina;
  final int porPagina;
}

typedef CatalogFetcher<T> = Future<PaginaCatalogo<T>> Function({
  required String query,
  required int pagina,
  required int porPagina,
});
