import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/pasto_entry.dart';
import '../../domain/usecases/get_pending_entries.dart';
import '../../domain/usecases/get_remote_entries.dart';

part 'pasto_entries_state.dart';

class PastoEntriesCubit extends Cubit<PastoEntriesState> {
  PastoEntriesCubit(this._getPendingEntries, this._getRemoteEntries)
    : super(const PastoEntriesState(entries: [], query: ''));

  final GetPendingEntries _getPendingEntries;
  final GetRemoteEntries _getRemoteEntries;

  Future<void> load() async {
    final entries = await _getPendingEntries();
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(state.copyWith(entries: entries));
  }

  Future<void> loadRemote({int limit = 100, int offset = 0}) async {
    final entries = await _getRemoteEntries(
      limit: limit,
      offset: offset,
      includeDeleted: false,
    );
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    emit(state.copyWith(entries: entries));
  }

  void search(String query) {
    emit(state.copyWith(query: query));
  }
}
