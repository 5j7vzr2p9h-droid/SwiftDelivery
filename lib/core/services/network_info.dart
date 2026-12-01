import 'package:connectivity_plus/connectivity_plus.dart';

abstract interface class NetworkInfo{
  Future<bool> get isDeviceConnected;
}

final class const NetworkInfoImpl(final Connectivity _connectivity) implements NetworkInfo{

  @override
  Future<bool> get isDeviceConnected => _connectivity.checkConnectivity()
    .then<bool>((List<ConnectivityResult> results) => !results.contains(ConnectivityResult.none));
}
