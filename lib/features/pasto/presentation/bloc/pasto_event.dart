part of 'pasto_bloc.dart';

sealed class PastoEvent extends Equatable {
  const PastoEvent();

  @override
  List<Object?> get props => [];
}

class SaveRequested extends PastoEvent {
  const SaveRequested({
    required this.lotNumber,
    required this.entryTime,
    required this.exitTime,
    this.photoBytes,
  });

  final String lotNumber;
  final DateTime entryTime;
  final DateTime exitTime;
  final Uint8List? photoBytes;

  @override
  List<Object?> get props => [lotNumber, entryTime, exitTime, photoBytes];
}

class SyncRequested extends PastoEvent {
  const SyncRequested();
}

class ConnectivityChanged extends PastoEvent {
  const ConnectivityChanged(this.status);

  final ConnectionStatus status;

  @override
  List<Object?> get props => [status];
}
