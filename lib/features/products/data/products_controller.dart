import '../../../core/state/paged_catalog_controller.dart';
import '../domain/producto.dart';
import 'products_repository.dart';

class ProductsController extends PagedCatalogController<Producto> {
  ProductsController(ProductsRepository repository)
    : _repository = repository,
      super(fetch: repository.listar);

  final ProductsRepository _repository;

  Future<void> guardar(Producto producto) async {
    if (producto.id.isEmpty) {
      await _repository.crear(producto);
    } else {
      await _repository.actualizar(producto);
    }
  }

  Future<void> eliminar(String id) async {
    await _repository.eliminar(id);
    await recargarTrasEliminar();
  }
}
