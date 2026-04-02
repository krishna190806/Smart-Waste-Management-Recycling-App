// Connectivity service — detects online/offline status using connectivity_plus 5.x
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  /// Stream of bool: true when connected, false when offline.
  /// In connectivity_plus 5.x, onConnectivityChanged emits a single ConnectivityResult.
  Stream<bool> get connectivityStream =>
      _connectivity.onConnectivityChanged.map(
        (result) => result != ConnectivityResult.none,
      );

  /// One-shot check: is the device currently online?
  Future<bool> isConnected() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }
}
