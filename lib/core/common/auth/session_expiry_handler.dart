import 'package:secondary_sales/core/common/auth/auth_tokens.dart';
import 'package:secondary_sales/core/common/navigator_key.dart';
import 'package:secondary_sales/core/routes/app_routes.dart';
import 'package:secondary_sales/core/routes/route_observer.dart';

/// The single owner of the "the session is gone, get the user back to sign-in"
/// path.
///
/// A screen usually has several requests in flight at once, so an expired
/// session surfaces as a burst of 401s and every one of them walks the
/// refresh-then-give-up path. Redirecting per failure pushes the sign-in page
/// repeatedly, which the user sees as the redirect happening several times over.
///
/// [expire] collapses a burst into one redirect with two guards:
///
/// - a latch, so calls arriving while the first one is still clearing tokens and
///   navigating share it, and return only once the user is on sign-in — the
///   requests that are failed then fail from pages that are already gone;
/// - a route check, so a late 401 — a request that was already on the wire when
///   the session died — does not push a second sign-in page on top of the first.
///   It relies on the sign-in route carrying its name, which `AppPages` gives
///   every route it builds.
///
/// Both guards release themselves, so a later expiry after a fresh sign-in
/// redirects normally.
class SessionExpiryHandler {
  SessionExpiryHandler({
    required TokenStore tokenStore,
    CurrentRouteObserver? routeObserver,
  }) : _tokenStore = tokenStore,
       _routeObserver = routeObserver ?? currentRouteObserver;

  final TokenStore _tokenStore;
  final CurrentRouteObserver _routeObserver;

  Future<void>? _expiring;

  Future<void> expire() => _expiring ??= _expire().whenComplete(() => _expiring = null);

  Future<void> _expire() async {
    await _tokenStore.clear();

    final navigator = navigatorKey.currentState;

    /// No navigator yet (expiry during startup) — the splash flow reads the
    /// cleared tokens and lands on sign-in by itself.
    if (navigator == null) return;

    if (_routeObserver.isCurrent(AppRoutes.signIn)) return;

    navigator.pushNamedAndRemoveUntil(AppRoutes.signIn, (route) => false);
  }
}
