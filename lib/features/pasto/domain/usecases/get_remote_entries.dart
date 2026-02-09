import '../entities/pasto_entry.dart';
import '../repositories/pasto_repository.dart';

class GetRemoteEntries {
  GetRemoteEntries(this._repository);

  final PastoRepository _repository;

  Future<List<PastoEntry>> call({
    int limit = 100,
    int offset = 0,
    bool includeDeleted = false,
  }) {
    return _repository.getRemoteEntries(
      limit: limit,
      offset: offset,
      includeDeleted: includeDeleted,
    );
  }
}
