import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/supabase_service.dart';
import 'utils/app_route_factory.dart';
import 'utils/app_routes.dart';
import 'utils/last_route_observer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://ozcwjsedywqxtcbwszkn.supabase.co',
    publishableKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im96Y3dqc2VkeXdxeHRjYndzemtuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTI1NTA2OTksImV4cCI6MjEwODEyNjY5OX0.96HNwwn8XCX6G7fW8dxMhhJO38b9Myd2mhCwwnu_oxY',
  );
  final preferences = await SharedPreferences.getInstance();
  await SupabaseService.instance.restoreCurrentUser();
  final routeObserver = LastRouteObserver(preferences);
  final restoredRoute = routeObserver.restoredRoute;
  final initialRoute = restoredRoute?['name'] as String? ?? AppRoutes.splash;
  final initialArguments = restoredRoute?['arguments'];
  runApp(
    MyApp(
      initialRoute: initialRoute,
      initialArguments: initialArguments,
      routeObserver: routeObserver,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    this.initialRoute = AppRoutes.splash,
    this.initialArguments,
    this.routeObserver,
    super.key,
  });

  final String initialRoute;
  final Object? initialArguments;
  final LastRouteObserver? routeObserver;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GOEING',
      initialRoute: initialRoute,
      onGenerateRoute: (settings) {
        if (settings.name == initialRoute && initialArguments != null) {
          return buildAppRoute(
            RouteSettings(name: settings.name, arguments: initialArguments),
          );
        }
        return buildAppRoute(settings);
      },
      navigatorObservers: [if (routeObserver != null) routeObserver!],
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3B6291)),
        useMaterial3: true,
      ),
    );
  }
}
