import 'package:flutter/material.dart';

final RouteObserver<PageRoute> appRouteObserver = RouteObserver<PageRoute>();

/// Tracks the page route currently on top of the navigator, so code running
/// outside the widget tree — interceptors, notification handlers — can tell
/// where the user already is before pushing a page.
///
/// Only [PageRoute]s are tracked: a dialog or bottom sheet above a page must not
/// change the answer to "which page is showing".
class CurrentRouteObserver extends NavigatorObserver {
  final List<Route<dynamic>> _pages = [];

  String? get currentRouteName => _pages.isEmpty ? null : _pages.last.settings.name;

  bool isCurrent(String routeName) => currentRouteName == routeName;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _pages.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _pages.remove(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _pages.remove(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = oldRoute == null ? -1 : _pages.indexOf(oldRoute);

    if (index == -1) {
      if (newRoute is PageRoute) _pages.add(newRoute);
      return;
    }

    if (newRoute is PageRoute) {
      _pages[index] = newRoute;
    } else {
      _pages.removeAt(index);
    }
  }
}

final CurrentRouteObserver currentRouteObserver = CurrentRouteObserver();
