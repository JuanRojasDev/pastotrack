import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/pasto_remote_data_source.dart';
import '../../data/models/pasto_entry_model.dart';
import '../../data/models/pasto_sync_models.dart';

class PastoSyncState {
  const PastoSyncState({this.loading = false, this.message});

  final bool loading;
  final String? message;

  PastoSyncState copyWith({bool? loading, String? message}) {
    return PastoSyncState(loading: loading ?? this.loading, message: message);
  }
}

class PastoSyncCubit extends Cubit<PastoSyncState> {
  PastoSyncCubit(this._remote) : super(const PastoSyncState());

  final PastoRemoteDataSource _remote;

  Future<void> push(List<PastoEntryModel> localItems) async {
    emit(state.copyWith(loading: true, message: null));
    try {
      final response = await _remote.syncPush(
        PastoSyncPushRequest(items: localItems),
      );
      emit(
        state.copyWith(
          loading: false,
          message: 'Sincronizados: ${response.accepted.length}',
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, message: e.toString()));
    }
  }

  Future<void> pull(int? cursor) async {
    emit(state.copyWith(loading: true, message: null));
    try {
      final response = await _remote.syncPull(cursor: cursor, limit: 500);
      emit(
        state.copyWith(
          loading: false,
          message: 'Recibidos: ${response.items.length}',
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, message: e.toString()));
    }
  }
}
