import '../repositories/pasto_repository.dart';

class SyncPastoEntries {
  SyncPastoEntries(this._repository);

  final PastoRepository _repository;

  Future<int> call() => _repository.syncPendingEntries();
}
