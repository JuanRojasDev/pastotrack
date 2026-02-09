import 'package:hive/hive.dart';

import '../models/pasto_entry_model.dart';

abstract class PastoLocalDataSource {
  Future<void> cacheEntry(PastoEntryModel entry);
  Future<List<PastoEntryModel>> getCachedEntries();
  Future<void> removeEntry(String id);
}

class PastoLocalDataSourceImpl implements PastoLocalDataSource {
  PastoLocalDataSourceImpl(this._box);

  final Box<PastoEntryModel> _box;

  @override
  Future<void> cacheEntry(PastoEntryModel entry) async {
    await _box.put(entry.id, entry);
  }

  @override
  Future<List<PastoEntryModel>> getCachedEntries() async {
    return _box.values.toList(growable: false);
  }

  @override
  Future<void> removeEntry(String id) async {
    await _box.delete(id);
  }
}
