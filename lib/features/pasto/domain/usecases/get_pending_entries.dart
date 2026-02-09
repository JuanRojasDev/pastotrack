import '../entities/pasto_entry.dart';
import '../repositories/pasto_repository.dart';

class GetPendingEntries {
  GetPendingEntries(this._repository);

  final PastoRepository _repository;

  Future<List<PastoEntry>> call() => _repository.getPendingEntries();
}
