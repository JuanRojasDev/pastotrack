import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

enum ConnectionStatus { connected, disconnected }

class ConnectivityService {
  ConnectivityService(this._connectivity, [this._checker]) {
    _statusStream = _connectivity.onConnectivityChanged
        .asyncMap((_) async => _mapStatus())
        .distinct();
  }

  final Connectivity _connectivity;
  final InternetConnectionChecker? _checker;

  late final Stream<ConnectionStatus> _statusStream;

  Stream<ConnectionStatus> get statusStream => _statusStream;

  Future<bool> get isConnected async {
    if (_checker != null) {
      return _checker!.hasConnection;
    }
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<ConnectionStatus> _mapStatus() async {
    final hasInternet = _checker != null
        ? await _checker!.hasConnection
        : (await _connectivity.checkConnectivity()) != ConnectivityResult.none;
    return hasInternet
        ? ConnectionStatus.connected
        : ConnectionStatus.disconnected;
  }
}
