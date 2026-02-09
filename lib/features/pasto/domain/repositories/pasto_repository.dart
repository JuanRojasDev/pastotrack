import '../entities/pasto_entry.dart';

enum SaveResult { online, offline }

abstract class PastoRepository {
  Future<SaveResult> saveEntry(PastoEntry entry);
  Future<int> syncPendingEntries();
  Future<List<PastoEntry>> getPendingEntries();
  Future<List<PastoEntry>> getRemoteEntries({
    int limit = 100,
    int offset = 0,
    bool includeDeleted = false,
  });
}
