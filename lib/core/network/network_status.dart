import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether the phone has a network connection right now.
///
/// It reports that a connection is up, not that the server answers. A repository checks it first
/// so an offline read goes straight to the phone's data instead of waiting out a request and its
/// retries; a request that still fails for lack of a network is caught by `isConnectionError`.
class NetworkStatus {
  final Connectivity connectivity;

  const NetworkStatus({required this.connectivity});

  Future<bool> isOnline() async {
    try {
      final results = await connectivity.checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } catch (_) {
      // Unknown counts as online: the request then decides.
      return true;
    }
  }
}
