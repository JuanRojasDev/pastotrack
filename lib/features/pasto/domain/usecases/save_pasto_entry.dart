import '../entities/pasto_entry.dart';
import '../repositories/pasto_repository.dart';

class SavePastoEntry {
  SavePastoEntry(this._repository);

  final PastoRepository _repository;

  Future<SaveResult> call(PastoEntry entry) => _repository.saveEntry(entry);
}
