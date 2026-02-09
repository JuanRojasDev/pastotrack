part of 'pasto_bloc.dart';

sealed class PastoState extends Equatable {
  const PastoState();

  @override
  List<Object?> get props => [];
}

class PastoInitial extends PastoState {
  const PastoInitial();
}

class PastoLoading extends PastoState {
  const PastoLoading();
}

class PastoSavedOnline extends PastoState {
  const PastoSavedOnline();
}

class PastoSavedOffline extends PastoState {
  const PastoSavedOffline();
}

class PastoSyncing extends PastoState {
  const PastoSyncing();
}

class PastoSyncSuccess extends PastoState {
  const PastoSyncSuccess({required this.syncedCount});

  final int syncedCount;

  @override
  List<Object?> get props => [syncedCount];
}

class PastoPermissionDenied extends PastoState {
  const PastoPermissionDenied();
}

class PastoConnectivity extends PastoState {
  const PastoConnectivity({required this.status});

  final ConnectionStatus status;

  @override
  List<Object?> get props => [status];
}

class PastoFailure extends PastoState {
  const PastoFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
