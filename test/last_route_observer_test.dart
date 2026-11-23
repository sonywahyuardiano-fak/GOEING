import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goeing/utils/last_route_observer.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'persists the current route and restores the previous route after pop',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final observer = LastRouteObserver(preferences);
      final homeRoute = MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/home'),
        builder: (_) => const SizedBox(),
      );
      final busRoute = MaterialPageRoute<void>(
        settings: RouteSettings(
          name: '/bus-detail',
          arguments: {
            'bus': {'id_bus': 'bus-1'},
            'passengers': 3,
          },
        ),
        builder: (_) => const SizedBox(),
      );

      observer.didPush(homeRoute, null);
      observer.didPush(busRoute, homeRoute);

      final savedBusRoute =
          jsonDecode(preferences.getString(LastRouteObserver.storageKey)!)
              as Map<String, dynamic>;
      expect(savedBusRoute['name'], '/bus-detail');
      expect(savedBusRoute['arguments']['passengers'], 3);

      observer.didPop(busRoute, homeRoute);

      final savedHomeRoute =
          jsonDecode(preferences.getString(LastRouteObserver.storageKey)!)
              as Map<String, dynamic>;
      expect(savedHomeRoute['name'], '/home');
    },
  );
}
