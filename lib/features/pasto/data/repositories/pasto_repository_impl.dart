import '../../domain/entities/pasto_entry.dart';
import '../../domain/repositories/pasto_repository.dart';
import '../../../../core/network/connectivity_service.dart';
import '../datasources/pasto_local_data_source.dart';
import '../datasources/pasto_remote_data_source.dart';
import '../models/pasto_entry_model.dart';
import '../models/pasto_sync_models.dart';

class PastoRepositoryImpl implements PastoRepository {
  PastoRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.connectivityService,
  });

  final PastoLocalDataSource localDataSource;
  final PastoRemoteDataSource remoteDataSource;
  final ConnectivityService connectivityService;

  @override
  Future<List<PastoEntry>> getPendingEntries() async {
    final cached = await localDataSource.getCachedEntries();
    return cached.map((e) => e.toEntity()).toList(growable: false);
  }

  @override
  Future<List<PastoEntry>> getRemoteEntries({
    int limit = 100,
    int offset = 0,
    bool includeDeleted = false,
  }) async {
    final isConnected = await connectivityService.isConnected;
    if (!isConnected) {
      return [];
    }
    final remote = await remoteDataSource.fetchEntries(
      limit: limit,
      offset: offset,
      includeDeleted: includeDeleted,
    );
    return remote.map((e) => e.toEntity()).toList(growable: false);
  }

  @override
  Future<SaveResult> saveEntry(PastoEntry entry) async {
    final model = PastoEntryModel.fromEntity(entry);
    final isConnected = await connectivityService.isConnected;
    if (isConnected) {
      // Online-first: create entry then upload photo via multipart if needed.
      final created = await remoteDataSource.createEntry(model);
      if (model.photoBytes != null) {
        final uploadId = _isUuid(created.id) ? created.id : model.id;
        await remoteDataSource.uploadEntryPhoto(uploadId, model.photoBytes!);
      }
      return SaveResult.online;
    }
    // Offline-first: append-only cache for later sync.
    await localDataSource.cacheEntry(model);
    return SaveResult.offline;
  }

  @override
  Future<int> syncPendingEntries() async {
    final isConnected = await connectivityService.isConnected;
    if (!isConnected) {
      return 0;
    }
    final cached = await localDataSource.getCachedEntries();

    if (cached.isNotEmpty) {
      final response = await remoteDataSource.syncPush(
        PastoSyncPushRequest(items: cached),
      );

      final acceptedIds = _filterUuidIds(response.accepted);
      final shouldAssumeAccepted = acceptedIds.isEmpty;

      for (final entry in cached) {
        final isAccepted =
            shouldAssumeAccepted || acceptedIds.contains(entry.id);
        if (!isAccepted) {
          continue;
        }
        if (entry.photoBytes != null) {
          await remoteDataSource.uploadEntryPhoto(entry.id, entry.photoBytes!);
        }
        await localDataSource.removeEntry(entry.id);
      }

      await remoteDataSource.syncPull();
      return response.accepted.length;
    }

    await remoteDataSource.syncPull();
    return 0;
  }

  bool _isUuid(String value) {
    final uuidRegex = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    return uuidRegex.hasMatch(value);
  }

  List<String> _filterUuidIds(List<String> ids) {
    return ids.where(_isUuid).toList(growable: false);
  }
}
