import 'dart:async';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/network/connectivity_service.dart';
import '../../domain/entities/pasto_entry.dart';
import '../../domain/repositories/pasto_repository.dart';
import '../../domain/usecases/save_pasto_entry.dart';
import '../../domain/usecases/sync_pasto_entries.dart';

part 'pasto_event.dart';
part 'pasto_state.dart';

class PastoBloc extends Bloc<PastoEvent, PastoState> {
  PastoBloc({
    required this.savePastoEntry,
    required this.syncPastoEntries,
    required this.connectivityService,
  }) : super(const PastoInitial()) {
    on<SaveRequested>(_onSaveRequested);
    on<SyncRequested>(_onSyncRequested);
    on<ConnectivityChanged>(_onConnectivityChanged);

    _connectivitySub = connectivityService.statusStream.listen((status) {
      add(ConnectivityChanged(status));
      if (status == ConnectionStatus.connected) {
        add(const SyncRequested());
      }
    });
  }

  final SavePastoEntry savePastoEntry;
  final SyncPastoEntries syncPastoEntries;
  final ConnectivityService connectivityService;

  StreamSubscription<ConnectionStatus>? _connectivitySub;

  Future<void> _onSaveRequested(
    SaveRequested event,
    Emitter<PastoState> emit,
  ) async {
    emit(const PastoLoading());
    try {
      final isConnected = await connectivityService.isConnected;
      if (!isConnected) {
        // Explicit permission gate before writing to local storage.
        final hasPermission = await _ensureStoragePermission();
        if (!hasPermission) {
          emit(const PastoPermissionDenied());
          return;
        }
      }

      final now = DateTime.now();
      final entryId = const Uuid().v4();
      final entry = PastoEntry(
        id: entryId,
        lotNumber: event.lotNumber,
        entryTime: event.entryTime,
        exitTime: event.exitTime,
        createdAt: now,
        photoBytes: event.photoBytes,
      );

      final result = await savePastoEntry(entry);
      if (result == SaveResult.offline) {
        emit(const PastoSavedOffline());
      } else {
        emit(const PastoSavedOnline());
      }
    } catch (error) {
      emit(PastoFailure(message: 'Error al guardar: ${error.toString()}'));
    }
  }

  Future<void> _onSyncRequested(
    SyncRequested event,
    Emitter<PastoState> emit,
  ) async {
    emit(const PastoSyncing());
    try {
      final synced = await syncPastoEntries();
      emit(PastoSyncSuccess(syncedCount: synced));
    } catch (error) {
      emit(
        PastoFailure(message: 'Error en sincronización: ${error.toString()}'),
      );
    }
  }

  void _onConnectivityChanged(
    ConnectivityChanged event,
    Emitter<PastoState> emit,
  ) {
    emit(PastoConnectivity(status: event.status));
  }

  Future<bool> _ensureStoragePermission() async {
    final photosStatus = await Permission.photos.status;
    if (photosStatus.isGranted) {
      return true;
    }
    final photosResult = await Permission.photos.request();
    if (photosResult.isGranted) {
      return true;
    }

    final storageStatus = await Permission.storage.status;
    if (storageStatus.isGranted) {
      return true;
    }
    final storageResult = await Permission.storage.request();
    return storageResult.isGranted;
  }

  @override
  Future<void> close() {
    _connectivitySub?.cancel();
    return super.close();
  }
}
