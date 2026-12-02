import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

/// Looks up the address the device presents to the internet, for `X-Public-IP`.
///
/// Unlike the local addresses, this costs a round-trip to an outside host, so it
/// is kept well clear of the request path: the value is fetched in the
/// background, cached, and re-fetched only when the network changes or
/// [minRefreshInterval] has elapsed. Until the first lookup lands the header is
/// simply absent — no request ever waits on it.
class PublicIpService {
  PublicIpService({
    required Dio dio,
    required Connectivity connectivity,
    this.endpoints = defaultEndpoints,
    this.minRefreshInterval = const Duration(minutes: 5),
  }) : _dio = dio,
       _connectivity = connectivity;

  final Dio _dio;
  final Connectivity _connectivity;

  /// Tried in order until one answers with something that parses as an address.
  /// Point this at an endpoint on our own infrastructure to keep the lookup
  /// in-house — it only has to echo the caller's IP as plain text.
  final List<String> endpoints;

  /// Floor on how often the network is asked, so a flapping connection cannot
  /// turn into a burst of lookups.
  final Duration minRefreshInterval;

  static const defaultEndpoints = [
    'https://api.ipify.org',
    'https://checkip.amazonaws.com',
  ];

  /// Longest valid textual address — an IPv4-mapped IPv6 one. Anything longer is
  /// a page, not an IP, and is not worth parsing.
  static const _maxAddressLength = 45;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Future<void>? _inFlight;
  DateTime? _lastAttempt;
  String? _publicIp;

  /// Null until the first successful lookup, and again whenever the device
  /// changes network.
  String? get publicIp => _publicIp;

  Future<void> init() async {
    /// Deliberately not awaited: a slow third-party host must not hold up app
    /// start.
    unawaited(refresh());

    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      /// The previous network's address is wrong the moment the network changes,
      /// so it is dropped up front rather than reported until the next lookup
      /// lands. Reporting a stale public IP is worse than reporting none.
      _publicIp = null;

      if (results.every((result) => result == ConnectivityResult.none)) return;

      unawaited(refresh(force: true));
    });
  }

  /// Shares one in-flight lookup between concurrent callers. [force] skips the
  /// [minRefreshInterval] throttle, for when the network is known to have moved.
  Future<void> refresh({bool force = false}) {
    final inFlight = _inFlight;
    if (inFlight != null) return inFlight;

    final last = _lastAttempt;
    if (!force && last != null && DateTime.now().difference(last) < minRefreshInterval) {
      return Future.value();
    }

    final lookup = _lookup().whenComplete(() => _inFlight = null);
    _inFlight = lookup;

    return lookup;
  }

  Future<void> _lookup() async {
    _lastAttempt = DateTime.now();

    for (final endpoint in endpoints) {
      try {
        final response = await _dio.get<String>(
          endpoint,
          options: Options(responseType: ResponseType.plain),
        );

        final ip = parseAddress(response.data);
        if (ip != null) {
          _publicIp = ip;
          return;
        }
      } catch (_) {
        /// Endpoint unreachable or refusing — fall through to the next one.
      }
    }
  }

  /// Captive portals answer these endpoints with an HTML login page rather than
  /// failing outright, so a body is only trusted once it parses as an address.
  static String? parseAddress(String? body) {
    final trimmed = body?.trim();

    if (trimmed == null || trimmed.isEmpty || trimmed.length > _maxAddressLength) return null;

    return InternetAddress.tryParse(trimmed) == null ? null : trimmed;
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
