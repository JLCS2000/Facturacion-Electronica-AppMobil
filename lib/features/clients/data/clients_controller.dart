import '../../../core/state/paged_catalog_controller.dart';
import '../domain/cliente.dart';
import '../domain/contribuyente.dart';
import 'clients_repository.dart';

class ClientsController extends PagedCatalogController<Cliente> {
  ClientsController(ClientsRepository repository)
    : _repository = repository,
      super(fetch: repository.listar);

  final ClientsRepository _repository;

  Future<void> guardar(Cliente cliente) async {
    if (cliente.id.isEmpty) {
      await _repository.crear(cliente);
    } else {
      await _repository.actualizar(cliente);
    }
  }

  Future<Contribuyente> consultarRnc(String rnc) =>
      _repository.consultarRnc(rnc);

  Future<void> eliminar(String id) async {
    await _repository.eliminar(id);
    await recargarTrasEliminar();
  }
}
