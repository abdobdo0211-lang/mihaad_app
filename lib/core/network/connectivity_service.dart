import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'network_status.dart';

class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Stream<NetworkStatus> watch() {
    return _connectivity.onConnectivityChanged.map(_mapResults).distinct();
  }

  Future<NetworkStatus> current() async {
    return _mapResults(await _connectivity.checkConnectivity());
  }

  NetworkStatus _mapResults(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.none)) {
      return NetworkStatus.offline;
    }
    return NetworkStatus.online;
  }
}
