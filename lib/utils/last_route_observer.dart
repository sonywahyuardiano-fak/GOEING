import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LastRouteObserver extends NavigatorObserver {
  static const storageKey = 'goeing_last_route';

  LastRouteObserver(this.preferences);

  final SharedPreferences preferences;
  final List<Route<dynamic>> _routes = [];

  Map<String, dynamic>? get restoredRoute {
    final stored = preferences.getString(storageKey);
    if (stored == null) return null;
    try {
      final decoded = jsonDecode(stored);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      preferences.remove(storageKey);
      return null;
    }
  }

  void _saveCurrentRoute() {
    if (_routes.isEmpty) {
      preferences.remove(storageKey);
      return;
    }

    final settings = _routes.last.settings;
    final name = settings.name;
    if (name == null) return;
    preferences.setString(
      storageKey,
      jsonEncode({'name': name, 'arguments': settings.arguments}),
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route.settings.name != null) {
      _routes.add(route);
      _saveCurrentRoute();
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _routes.remove(route);
    _saveCurrentRoute();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _routes.remove(route);
    _saveCurrentRoute();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    final oldIndex = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (oldIndex >= 0) {
      _routes.removeAt(oldIndex);
      if (newRoute?.settings.name != null) {
        _routes.insert(oldIndex, newRoute!);
      }
    } else if (newRoute?.settings.name != null) {
      _routes.add(newRoute!);
    }
    _saveCurrentRoute();
  }
}
